package needle

import (
	"context"
	"crypto/md5"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"strings"
	"time"

	"github.com/Jeffail/tunny"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/base/pkg/cache"
	"go.uber.org/zap"
)

const maxIDLength = 8

type Sequence struct {
	ID   string `json:"id"`   // The identifier for the sequence
	Data string `json:"data"` // The sequence data, sanitized to remove whitespace and newlines.
}

type SequenceList []Sequence

func (l SequenceList) Len() int {
	return len(l)
}

func (l SequenceList) Reverse() SequenceList {
	results := make(SequenceList, len(l))
	for i, seq := range l {
		results[i] = seq.Reverse()
	}
	return results
}

func (l SequenceList) Fasta() string {
	results := make([]string, len(l))
	for i, seq := range l {
		results[i] = seq.Fasta()
	}
	return strings.Join(results, "\n")
}

func (l SequenceList) escapedFasta() string {
	results := make([]string, len(l))
	for i, seq := range l {
		results[i] = seq.escapedFasta()
	}
	return strings.Join(results, "\n")
}

func (s *Sequence) Reverse() Sequence {
	return Sequence{
		ID:   s.ID,
		Data: reverseString(s.Data),
	}
}

func (s *Sequence) Fasta() string {
	return fmt.Sprintf(">%s\n%s", s.ID, s.Data)
}

func (s *Sequence) escapedID() string {
	h := md5.New()
	if _, err := h.Write([]byte(s.ID)); err != nil {
		panic(errors.Wrap(err, "hashing ID"))
	}
	hash := hex.EncodeToString(h.Sum(nil))
	if len(hash) > maxIDLength {
		hash = hash[:maxIDLength]
	}
	return hash
}

func (s *Sequence) escapedFasta() string {
	return fmt.Sprintf(
		">%s\n%s",
		s.escapedID(),
		s.Data,
	)
}

// Command line options for EMBOSS needle.
type Input struct {
	GapOpen   float64    `json:"gapopen"`             // the gap open penalty
	GapExtend float64    `json:"gapextend"`           // the gap extend penalty
	EndOpen   float64    `json:"endopen"`             // the end open penalty
	EndExtend float64    `json:"endextend"`           // the end extend penalty
	SeqA      []Sequence `json:"seqa"`                //
	SeqB      []Sequence `json:"seqb"`                //
	Direction string     `json:"direction,omitempty"` // the direction of the alignment, either "forward", "backward", or "both". Default is "both".
}

func (i *Input) ShouldRunForward() bool {
	return i.Direction == "" || i.Direction == "forward" || i.Direction == "both"
}

func (i *Input) ShouldRunBackward() bool {
	return i.Direction == "" || i.Direction == "backward" || i.Direction == "both"
}

type AlignmentSequence struct {
	ID     string `json:"i"` // The identifier for the sequence
	Start  int64  `json:"s"` // Start index of the sequence in the alignment
	End    int64  `json:"e"` // End index of the sequence in the
	Offset int64  `json:"o"` // Offset in the sequence data where the alignment starts
	Data   string `json:"d"` // The sequence data, sanitized to remove whitespace and newlines.
}

type AlignmentHeader struct {
	Identity   int64   `json:"i"` // Number of identical characters in the alignment
	Similarity int64   `json:"m"` // Number of similar characters in the alignment
	Gaps       int64   `json:"g"` // Number of gaps in the alignment
	Score      float64 `json:"c"` // Alignment score
}

// A structure that richly represents an alignment between two sequences.
type Alignment struct {
	AlignmentHeader
	A          *AlignmentSequence `json:"a"` // The first sequence in the alignment
	B          *AlignmentSequence `json:"b"` // The second sequence in the alignment
	Data       string             `json:"d"` // Alignment data in a simple format
	DataOffset int64              `json:"o"` // Offset in the data string where the alignment starts
	Forward    bool               `json:"f"` // Indicates if this alignment is in the forward direction
}

// A structure that richly represents results from invoking needle.
type NeedleResult struct {
	Alignments map[string]map[string]*Alignment `json:"a"` // <IdA, <IdB, Result>>
	//Stdout     string                           `json:"o"` // Raw stdout from the needle command
	//Stderr     string                           `json:"e"` // Raw stderr from the needle command
}

// Output structure that contains results from running needle in both directions.
type Output struct {
	Args     []string        `json:"a"`           // Command line arguments used to invoke needle
	Forward  []*NeedleResult `json:"f,omitempty"` // Forward results
	Backward []*NeedleResult `json:"b,omitempty"` // Backward results
}

func hashInvocation(seqA Sequence, seqB Sequence, commonArgs []string) string {
	h := md5.New()
	for _, arg := range commonArgs {
		_, _ = h.Write([]byte(arg))
	}
	_, _ = h.Write([]byte(seqA.ID))
	_, _ = h.Write([]byte(seqA.Data))
	_, _ = h.Write([]byte(seqB.ID))
	if _, err := h.Write([]byte(seqB.Data)); err != nil {
		panic(errors.Wrap(err, "hashing sequence data"))
	}
	return hex.EncodeToString(h.Sum(nil))
}

func runAlignmentSync(
	ctx context.Context,
	seqA Sequence,
	seqB Sequence,
	commonArgs []string,
	forward bool,
	c cache.Cache,
	log *zap.Logger,
) (*NeedleResult, error) {
	if log != nil {
		log = log.With(
			zap.String("a", seqA.ID),
			zap.String("b", seqB.ID),
			zap.Bool("forward", forward))
	}
	hash := hashInvocation(seqA, seqB, commonArgs)
	if c != nil {
		// Attempt to use the cache.
		if v, err := c.Get(ctx, hash); err == nil {
			var result NeedleResult
			if err := json.Unmarshal(v, &result); err != nil {
				return nil, errors.Wrap(err, "unmarshal cached result")
			}
			return &result, nil
		} else if err != cache.ErrNotCached {
			return nil, errors.Wrapf(err, "cache.Get")
		}
	}
	start := time.Now()
	result, err := execNeedle(ctx, seqA, []Sequence{seqB}, forward, commonArgs)
	if err != nil {
		return nil, errors.Wrap(err, "execNeedle")
	}
	if log != nil {
		log.Debug("needle finished", base.Elapsed(start))
	}
	if c != nil {
		// Update the cache with the result.
		body, err := json.Marshal(result)
		if err != nil {
			return nil, errors.Wrap(err, "marshal result")
		}
		if err := c.Set(ctx, hash, 0, body); err != nil {
			return nil, errors.Wrapf(err, "cache.Set")
		}
	}
	return result, nil
}

func Run(ctx context.Context, input *Input, log *zap.Logger) (out *Output, err error) {
	return RunWithCache(ctx, input, nil, log)
}

type job struct {
	seqA    Sequence
	seqB    Sequence
	forward bool
}

// RunWithCache invokes needle with the provided configuration.
func RunWithCache(ctx context.Context, input *Input, c cache.Cache, log *zap.Logger) (*Output, error) {
	commonArgs := []string{
		"-auto",
		"-snucleotide1",
		"-snucleotide2",
		"-datafile", "EDNAFULL",
		"-aformat3", "simple",
		"-outfile", "/dev/stdout",
		"-gapopen", fmt.Sprintf("%.1f", input.GapOpen),
		"-gapextend", fmt.Sprintf("%.1f", input.GapExtend),
		"-endopen", fmt.Sprintf("%.1f", input.EndOpen),
		"-endextend", fmt.Sprintf("%.1f", input.EndExtend),
		"-awidth", "9999999999", // Set a very large width to avoid line breaks in output
	}
	out := &Output{Args: commonArgs}
	pool := tunny.NewFunc(2, func(payload any) any {
		p := payload.(job)
		if !p.forward {
			p.seqB = p.seqB.Reverse()
		}
		ctx, cancel := context.WithCancel(ctx)
		defer cancel()
		result, err := runAlignmentSync(
			ctx,
			p.seqA,
			p.seqB,
			commonArgs,
			p.forward,
			c,
			log,
		)
		if err != nil {
			return errors.Wrap(err, "runSingle")
		}
		return result
	})
	defer pool.Close()
	var forwards, backwards []<-chan any
	if input.ShouldRunForward() {
		forwards = runAlignmentsWithPool(input.SeqA, input.SeqB, true, pool)
		out.Forward = make([]*NeedleResult, len(forwards))
	}
	if input.ShouldRunBackward() {
		backwards = runAlignmentsWithPool(input.SeqA, input.SeqB, false, pool)
		out.Backward = make([]*NeedleResult, len(backwards))
	}
	for i, done := range forwards {
		select {
		case <-ctx.Done():
			return nil, errors.Wrap(ctx.Err(), "context")
		case result := <-done:
			if err, ok := result.(error); ok {
				return nil, errors.Wrap(err, "forward result")
			}
			out.Forward[i] = result.(*NeedleResult)
		}
	}
	for i, done := range backwards {
		select {
		case <-ctx.Done():
			return nil, errors.Wrap(ctx.Err(), "context")
		case result := <-done:
			if err, ok := result.(error); ok {
				return nil, errors.Wrap(err, "backward result")
			}
			out.Backward[i] = result.(*NeedleResult)
		}
	}
	return out, nil
}

func runAlignmentsWithPool(
	first []Sequence,
	second []Sequence,
	forward bool,
	pool *tunny.Pool,
) []<-chan any {
	var dones []<-chan any
	for _, seqA := range first {
		for _, seqB := range second {
			if forward && seqA.ID == seqB.ID {
				// Skip forward self-alignments.
				continue
			}
			done := make(chan any, 1)
			go func(done chan<- any) {
				done <- pool.Process(job{seqA, seqB, forward})
				close(done)
			}(done)
			dones = append(dones, done)
		}
	}
	return dones
}

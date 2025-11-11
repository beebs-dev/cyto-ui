package needle

import (
	"bytes"
	"context"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"

	"github.com/pkg/errors"
)

const tmpDir = "/tmp"

// execNeedle executes the needle command with the provided sequences.
func execNeedle(
	ctx context.Context,
	aseq Sequence,
	bseqs SequenceList,
	forward bool,
	commonArgs []string,
) (*NeedleResult, error) {
	// Generate unique temporary file names for the sequences.
	apath := filepath.Join(tmpDir, fmt.Sprintf("in-%s.aseq", randString()))
	bpath := filepath.Join(tmpDir, fmt.Sprintf("in-%s.bseq", randString()))

	// Write the first sequence to a temporary file.
	if err := os.WriteFile(apath, []byte(aseq.escapedFasta()), 0644); err != nil {
		return nil, errors.Wrap(err, "write aseq")
	}
	defer os.Remove(apath)

	// Write the second sequences to a temporary file.
	if err := os.WriteFile(bpath, []byte(bseqs.escapedFasta()), 0644); err != nil {
		return nil, errors.Wrap(err, "write bseq")
	}
	defer os.Remove(bpath)

	args := append(commonArgs, []string{
		"-asequence", apath,
		"-bsequence", bpath,
	}...)
	cmd := exec.CommandContext(ctx, "needle", args...)
	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr

	if err := cmd.Start(); err != nil {
		return nil, errors.Wrapf(err, "start command: stdout=%s, stderr=%s", stdout.String(), stderr.String())
	}
	if err := cmd.Wait(); err != nil {
		return nil, errors.Wrapf(err, "wait command: aseq=%#v, bseqs=%#v, stdout=%s, stderr=%s", aseq, bseqs, stdout.String(), stderr.String())
	}

	// Decode the output in a parallel goroutine. It's unclear if needle
	// actually writes to stdout while alignments are being processed,
	// so we're not going to bother making it work in a streaming fashion.
	done := make(chan interface{}, 1)
	go func() {
		ctx, cancel := context.WithCancel(ctx)
		defer cancel()
		defer close(done)
		result, err := decodeResult(
			ctx,
			aseq,
			bseqs,
			forward,
			bytes.NewReader(stdout.Bytes()),
		)
		if err != nil {
			done <- err
			return
		}
		done <- result
	}()

	select {
	case <-ctx.Done():
		return nil, errors.Wrap(ctx.Err(), "context")
	case result := <-done:
		if err, ok := result.(error); ok {
			return nil, errors.Wrap(err, "decode result")
		}
		//fmt.Println(stdout.String())
		return &NeedleResult{
			Alignments: result.(map[string]map[string]*Alignment),
			//Stdout:     stdout.String(),
			//Stderr:     stderr.String(),
		}, nil
	}
}

package needle

import (
	"bufio"
	"context"
	"fmt"
	"io"
	"strconv"
	"strings"

	"github.com/pkg/errors"
)

const (
	resultHeaderSep    = "#======================================="
	subresultHeaderSep = "#---------------------------------------"
	mainHeaderSep      = "########################################"
)

// decodeResult decodes the result from the needle output into a structured format.
func decodeResult(
	ctx context.Context,
	aseq Sequence,
	bseqs SequenceList,
	forward bool,
	r io.Reader,
) (map[string]map[string]*Alignment, error) {
	ctx, cancel := context.WithCancel(ctx)
	defer cancel()
	lines := make(chan string)
	done := make(chan error, 20)
	go func() {
		defer close(lines)
		defer close(done)
		scanner := bufio.NewScanner(r)
		for {
			if !scanner.Scan() {
				done <- scanner.Err()
				return
			}
			line := scanner.Text()
			select {
			case <-ctx.Done():
				done <- ctx.Err()
				return
			case lines <- line:
			}
		}
	}()
	if err := skipHeader(ctx, lines); err != nil {
		return nil, errors.Wrap(err, "skipHeader")
	}
	idLookup := map[string]string{aseq.escapedID(): aseq.ID}
	for _, seq := range bseqs {
		idLookup[seq.escapedID()] = seq.ID
	}
	results := make(map[string]map[string]*Alignment)
	for {
		select {
		case <-ctx.Done():
			return nil, errors.Wrap(ctx.Err(), "context")
		case err := <-done:
			if err != nil {
				return nil, errors.Wrap(err, "line reader terminated with error")
			}
			// Don't return in case there are still lines to parse.
		default:
			result, err := readAlignment(ctx, idLookup, lines)
			if err == io.EOF {
				return results, nil
			} else if err != nil {
				return nil, errors.Wrap(err, "readAlignment")
			}
			result.Forward = forward
			if v, ok := results[result.A.ID]; ok {
				v[result.B.ID] = result
			} else {
				results[result.A.ID] = map[string]*Alignment{result.B.ID: result}
			}
		}
	}
}

func readAlignment(ctx context.Context, idLookup map[string]string, lines <-chan string) (*Alignment, error) {
	header, err := readHeader(ctx, lines)
	if err != nil {
		return nil, err
	}
	result := &Alignment{AlignmentHeader: *header}
	result.A, err = readSeqLine(ctx, idLookup, lines)
	if err != nil {
		return nil, errors.Wrap(err, "first readSeqLine")
	}
	result.Data, result.DataOffset, err = readAlignmentData(ctx, lines)
	if err != nil {
		return nil, errors.Wrap(err, "readAlignmentData")
	}
	result.B, err = readSeqLine(ctx, idLookup, lines)
	if err != nil {
		return nil, errors.Wrap(err, "second readSeqLine")
	}
	return result, nil
}

type field struct {
	offset int
	value  string
}

func splitFields(line string) (fields []field) {
	for i := 0; i < len(line); i++ {
		if line[i] == ' ' {
			continue
		}
		start := i
		end := i + 1
		for j := end; j < len(line); j++ {
			if line[j] == ' ' {
				break
			}
			end++
		}
		fields = append(fields, field{
			offset: start,
			value:  line[start:end],
		})
		i = end - 1 // Move i to the end of the current field.
	}
	return
}

func readSeqLine(ctx context.Context, idLookup map[string]string, lines <-chan string) (*AlignmentSequence, error) {
	line, err := readLine(ctx, lines)
	if err != nil {
		return nil, errors.Wrap(err, "readLine")
	}
	parts := splitFields(line)
	if len(parts) == 0 {
		return nil, fmt.Errorf("empty sequence line: '%s'", line)
	}
	var id string
	if parts[0].offset == 0 {
		// The line starts with a fasta ID.
		var ok bool
		id, ok = idLookup[parts[0].value]
		if !ok {
			return nil, fmt.Errorf(
				"unknown sequence ID '%s' in line '%s', expected one of %v",
				parts[0].value,
				line,
				idLookup,
			)
		}
		parts = parts[1:]
	}
	if len(parts) != 3 {
		return nil, fmt.Errorf(
			"invalid sequence line format: '%s', expected format '[id] startIndex sequence endIndex', got %#v",
			line,
			parts,
		)
	}
	start, err := strconv.ParseInt(parts[0].value, 10, 64)
	if err != nil {
		return nil, errors.Wrap(err, "parse start index")
	}
	data := strings.TrimRight(parts[1].value, " ")
	offset := int64(parts[1].offset)
	end, err := strconv.ParseInt(parts[2].value, 10, 64)
	if err != nil {
		return nil, errors.Wrap(err, "parse end index")
	}
	return &AlignmentSequence{
		ID:     id,
		Start:  start,
		End:    end,
		Data:   data,
		Offset: offset,
	}, nil
}

func readAlignmentData(ctx context.Context, lines <-chan string) (data string, dataOffset int64, err error) {
	line, err := readLine(ctx, lines)
	if err != nil {
		return "", 0, errors.Wrap(err, "readLine")
	}
	line = strings.TrimRight(line, " ")
	for i := 0; i < len(line); i++ {
		if line[i] != ' ' {
			return line[i:], int64(i), nil
		}
	}
	return "", 0, fmt.Errorf("unreachable branch detected")
}

func readLine(ctx context.Context, lines <-chan string) (string, error) {
	select {
	case <-ctx.Done():
		return "", errors.Wrap(ctx.Err(), "context")
	case line, ok := <-lines:
		if !ok {
			return "", io.EOF
		}
		return line, nil
	}
}

func expectLine(ctx context.Context, lines <-chan string, expected string) error {
	line, err := readLine(ctx, lines)
	if err != nil {
		return err
	}
	if line != expected {
		return fmt.Errorf("expected line '%s', got '%s'", expected, line)
	}
	return nil
}

func readValues(ctx context.Context, lines <-chan string) (Header, error) {
	result := make(Header)
	for {
		select {
		case <-ctx.Done():
			return nil, errors.Wrap(ctx.Err(), "context")
		case line, ok := <-lines:
			if !ok {
				return nil, io.EOF
			}
			line = strings.TrimSpace(line)
			if line == "#" {
				continue
			}
			if line == "#=======================================" {
				return result, nil
			}
			parts := strings.SplitN(line, ":", 2)
			if len(parts) != 2 {
				return nil, fmt.Errorf("invalid line format: '%s', expected 'key: value'", line)
			}
			key := strings.TrimSpace(parts[0][2:])
			value := strings.TrimSpace(parts[1])
			result[key] = value
		}
	}
}

func readHeader(ctx context.Context, lines <-chan string) (*AlignmentHeader, error) {
	for {
		line, err := readLine(ctx, lines)
		if err != nil {
			return nil, err
		}
		if line == resultHeaderSep {
			break
		} else if line == "" || line == subresultHeaderSep {
			continue
		} else {
			return nil, fmt.Errorf("expected header separator '%s' or '%s', got '%s'", resultHeaderSep, subresultHeaderSep, line)
		}
	}
	if err := expectLine(ctx, lines, "#"); err != nil {
		return nil, errors.Wrap(err, "expected empty comment line")
	}
	h, err := readValues(ctx, lines)
	if err != nil {
		return nil, errors.Wrap(err, "parse values")
	}
	if err := expectLine(ctx, lines, ""); err != nil {
		return nil, errors.Wrap(err, "expected empty line after header separator")
	}
	result := new(AlignmentHeader)
	if result.Identity, err = h.IntNumeratorValue("Identity"); err != nil {
		return nil, err
	}
	if result.Similarity, err = h.IntNumeratorValue("Similarity"); err != nil {
		return nil, err
	}
	if result.Gaps, err = h.IntNumeratorValue("Gaps"); err != nil {
		return nil, err
	}
	if result.Score, err = h.Float64Value("Score"); err != nil {
		return nil, err
	}
	return result, nil
}

type Header map[string]string

func (h Header) Float64Value(key string) (float64, error) {
	v, err := h.StringValue(key)
	if err != nil {
		return 0, err
	}
	f, err := strconv.ParseFloat(v, 64)
	if err != nil {
		return 0, errors.Wrapf(err, "parse float '%s' for key '%s'", v, key)
	}
	return f, nil
}

func (h Header) IntNumeratorValue(key string) (int64, error) {
	v, err := h.StringValue(key)
	if err != nil {
		return 0, err
	}
	slash := strings.Index(v, "/")
	if slash == -1 {
		return 0, fmt.Errorf(
			"invalid header value for key '%s': '%s', expected format 'numerator/denominator'",
			key,
			v,
		)
	}
	numerator, err := strconv.ParseInt(v[:slash], 10, 64)
	if err != nil {
		return 0, errors.Wrapf(err, "parse numerator '%s' for key '%s'", v[:slash], key)
	}
	return numerator, nil
}

func (h Header) StringValue(key string) (string, error) {
	v, ok := h[key]
	if !ok {
		return "", fmt.Errorf("missing header value for key '%s'", key)
	}
	return v, nil
}

// skipUntilHeaderSep seeks to the body of the needle output, skipping any initial comments.
func skipUntilHeaderSep(ctx context.Context, lines <-chan string) error {
	for {
		select {
		case <-ctx.Done():
			return errors.Wrap(ctx.Err(), "context")
		case line, ok := <-lines:
			if !ok {
				return io.ErrUnexpectedEOF
			}
			line = strings.TrimSpace(line)
			if line == mainHeaderSep {
				return nil
			}
		}

	}
}

func skipHeader(ctx context.Context, lines <-chan string) error {
	if err := skipUntilHeaderSep(ctx, lines); err != nil {
		return errors.Wrap(err, "seek body")
	}
	if err := skipUntilHeaderSep(ctx, lines); err != nil {
		return errors.Wrap(err, "seek body")
	}
	select {
	case <-ctx.Done():
		return errors.Wrap(ctx.Err(), "context")
	case line, ok := <-lines:
		if !ok {
			return io.ErrUnexpectedEOF
		}
		if line == "" {
			return nil
		}
		return fmt.Errorf("expected empty line after header, got '%s'", line)
	}
}

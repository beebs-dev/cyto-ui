package server

import (
	"context"
	"strings"

	"github.com/pkg/errors"
	acidsync "github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/needlesv/pkg/needle"
)

func (s *Server) resolveInputs(ctx context.Context, inputs []string) (results []needle.Sequence, err error) {
	seqs := make(map[string]needle.Sequence)
	for _, input := range inputs {
		resolved, err := s.resolve(ctx, input)
		if err != nil {
			return nil, err
		}
		for _, r := range resolved {
			seqs[r.ID] = r
		}
	}
	for _, seq := range seqs {
		results = append(results, seq)
	}
	return results, nil
}

func (s *Server) resolve(ctx context.Context, input string) (results []needle.Sequence, err error) {
	lines := strings.Split(input, "\n")
	for _, line := range lines {
		if line == "" {
			continue
		}
		if line[0] == '>' || line[0] == ';' {
			id := line[1:]
			space := strings.Index(id, " ")
			if space != -1 {
				// Remove the description/metadata/etc.
				id = id[:space]
			}
			if strings.HasSuffix(id, "/") {
				// Get the directory and accumulate all of the sequences.
				result, err := s.acidSync.ListSequences(ctx, acidsync.ListSequencesRequest{
					Filter: id,
				})
				if err != nil {
					return nil, errors.Wrap(err, "acidsync.GetSequence")
				}
				for _, seq := range result.Sequences {
					results = append(results, needle.Sequence{
						ID:   seq.ID,
						Data: seq.Data,
					})
				}
				continue
			}
			seq, err := s.acidSync.GetSequence(ctx, acidsync.GetSequenceRequest{ID: id})
			if err != nil {
				return nil, errors.Wrap(err, "acidsync.GetSequence")
			}
			results = append(results, needle.Sequence{
				ID:   seq.ID,
				Data: seq.Data,
			})
		}
	}
	return results, nil
}

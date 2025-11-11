package server

import (
	"context"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

func (s *Server) ListSequences(ctx context.Context, req api.ListSequencesRequest) (*api.SequenceDb, error) {
	seqs, err := s.store.ListSequences(ctx, req.Filter)
	if err != nil {
		return nil, errors.Wrap(err, "store.ListSequences")
	}
	return &api.SequenceDb{
		Sequences: seqs,
	}, nil
}

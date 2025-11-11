package server

import (
	"context"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

func (s *Server) GetSequence(ctx context.Context, req api.GetSequenceRequest) (*api.Sequence, error) {
	seq, err := s.store.GetSequence(ctx, req.ID)
	if err != nil {
		return nil, errors.Wrap(err, "store.GetSequence")
	}
	return seq, nil
}

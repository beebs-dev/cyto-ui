package server

import (
	"context"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"go.uber.org/zap"
)

func (s *Server) DeleteSequence(ctx context.Context, req api.DeleteSequenceRequest) (*api.ChangeResult, error) {
	deletedIDs, err := s.store.DeleteSequences(ctx, req.IDs)
	if err != nil {
		return nil, errors.Wrap(err, "store.DeleteSequence")
	}
	s.log.Debug("Deleted sequences",
		zap.Strings("ids", deletedIDs))
	return &api.ChangeResult{
		ChangeIDs: deletedIDs,
	}, nil
}

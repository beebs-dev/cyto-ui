package server

import (
	"context"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"go.uber.org/zap"
)

func (s *Server) CreateSequences(ctx context.Context, req api.CreateSequencesRequest) (*api.ChangeResult, error) {
	// TODO: RBAC to ensure the user has permission to create a sequence in the project
	// TODO: run RBAC on req.SubmitterID

	// Gateway ensures that submitterID is authoritative.
	// We must force the creatorID to be the same as submitterID.
	s.log.Debug("Creating sequences...", zap.Strings("deleteIDs", req.DeleteIDs))
	for _, seq := range req.Sequences {
		data := seq.Data
		if len(data) > 100 {
			data = data[:100] + "..." // truncate for logging
		}
		s.log.Debug("Creating sequence...",
			zap.String("id", seq.ID),
			zap.String("creatorID", seq.CreatorID),
			zap.Int("type", seq.Type),
			zap.String("data", data),
			zap.String("timestamp", seq.Timestamp),
			zap.String("description", seq.Description))
	}
	changeIDs, err := s.store.CreateSequences(ctx, req.Sequences, req.DeleteIDs)
	if err != nil {
		return nil, errors.Wrap(err, "store.CreateSequences")
	}
	if len(changeIDs) > 0 {
		s.log.Debug("Created sequences",
			zap.Strings("changeIDs", changeIDs))
	} else {
		s.log.Debug("CreateSequences: no sequences changed")
	}
	return &api.ChangeResult{ChangeIDs: changeIDs}, nil
}

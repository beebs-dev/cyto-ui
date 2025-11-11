package server

import (
	"context"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"go.uber.org/zap"
)

func (s *Server) CreateSequence(ctx context.Context, req api.CreateSequenceRequest) (*api.ChangeResult, error) {
	// TODO: RBAC to ensure the user has permission to create a sequence in the project
	// TODO: run RBAC on req.SubmitterID

	// Gateway ensures that submitterID is authoritative.
	// We must force the creatorID to be the same as submitterID.
	req.Sequence.CreatorID = req.SubmitterID
	changed, err := s.store.CreateSequence(ctx, &req.Sequence)
	if err != nil {
		return nil, errors.Wrap(err, "store")
	}
	var changeIDs []string
	if changed {
		s.log.Debug("Created sequence",
			zap.String("id", req.Sequence.ID))
		changeIDs = []string{req.Sequence.ID}
	} else {
		s.log.Debug("CreateSequence: no sequence changed")
	}
	return &api.ChangeResult{ChangeIDs: changeIDs}, nil
}

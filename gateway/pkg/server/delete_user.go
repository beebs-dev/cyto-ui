package server

import (
	"context"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam/api"
	"go.uber.org/zap"
)

func (s *Server) DeleteUser(ctx context.Context, req api.DeleteUser) (_ *api.Void, err error) {
	if req.ID == "" {
		user, err := s.iam.GetUser(ctx, req.Username)
		if err == iam.ErrUserNotFound {
			if req.DeleteProjects && req.ID != "" {
				// try and delete the projects anyway
				s.log.Debug("deleteProjects is true, implement this later",
					zap.String("username", req.Username),
					zap.Bool("deleteProjects", req.DeleteProjects))
			}
			return &api.Void{}, nil
		} else if err != nil {
			return nil, errors.Wrap(err, "iam.GetUser")
		}
		req.ID = user.ID
	}
	if err := s.iam.DeleteUser(context.Background(), req.Username); err != nil && err != iam.ErrUserNotFound {
		return nil, errors.Wrap(err, "iam.DeleteUser")
	}
	if req.DeleteProjects {
		s.log.Debug("deleteProjects is true, implement this later",
			zap.String("username", req.Username),
			zap.Bool("deleteProjects", req.DeleteProjects))
	}
	s.log.Debug("deleted user",
		zap.String("userID", req.ID),
		zap.String("username", req.Username),
		zap.Bool("deleteProjects", req.DeleteProjects))
	return &api.Void{}, nil
}

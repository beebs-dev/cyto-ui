package store

import (
	"context"
	"errors"
	"fmt"

	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

var (
	ErrResourceNotFound = errors.New("resource not found")
)

type Store interface {
	CreateProject(ctx context.Context, project *api.Project) error
	DeleteProject(ctx context.Context, id string) error
	ListProjects(ctx context.Context) ([]*api.Project, error)
	ListProjectsCreatedBy(ctx context.Context, userID string) ([]*api.Project, error)
	GetProject(ctx context.Context, id string) (*api.Project, error)
	GetProjectByName(ctx context.Context, name string) (*api.Project, error)
	CreateSequence(ctx context.Context, seq *api.Sequence) (bool, error)
	CreateSequences(ctx context.Context, seqs []*api.Sequence, deleteIDs []string) ([]string, error)
	GetSequence(ctx context.Context, id string) (*api.Sequence, error)
	ListSequences(ctx context.Context, filter string) ([]*api.Sequence, error)
	DeleteSequence(ctx context.Context, id string) (bool, error)
	DeleteSequences(ctx context.Context, ids []string) ([]string, error)
}

func ScopedResourceID(projectID, id string) string {
	return fmt.Sprintf("%s:%s", projectID, id)
}

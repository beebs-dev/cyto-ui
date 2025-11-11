package store

import (
	"context"

	"github.com/thavlik/mirbase/pkg/mirbase"
)

var ErrNotFound = "not found"

type Store interface {
	Close() error
	Search(ctx context.Context, query string) ([]*mirbase.MiRNA, error)
	SearchPaginated(ctx context.Context, query string, page, pageSize int) ([]*mirbase.MiRNA, error)
}

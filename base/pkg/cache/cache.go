package cache

import (
	"context"
	"errors"
	"time"
)

var ErrNotCached = errors.New("not cached")

type Cache interface {
	Get(ctx context.Context, id string) ([]byte, error)
	Set(ctx context.Context, id string, t time.Duration, value []byte) error
	Clear(ctx context.Context) error
}

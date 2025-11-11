package sql_store

import (
	"context"
	"database/sql"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/mirbasesv/pkg/store"
	"github.com/thavlik/mirbase/pkg/store/init_store"
)

type sqlStore struct {
	ctx    context.Context
	cancel context.CancelFunc
	db     *sql.DB
}

func InitSqlite(ctx context.Context, path string) (store.Store, error) {
	db, err := init_store.Open(path, false)
	if err != nil {
		return nil, errors.Wrap(err, "failed to initialize store")
	}
	return NewSqlStore(ctx, db), nil
}

func NewSqlStore(
	ctx context.Context,
	db *sql.DB,
) store.Store {
	ctx, cancel := context.WithCancel(ctx)
	return &sqlStore{
		ctx:    ctx,
		cancel: cancel,
		db:     db,
	}
}

func (s *sqlStore) Close() error {
	return s.db.Close()
}

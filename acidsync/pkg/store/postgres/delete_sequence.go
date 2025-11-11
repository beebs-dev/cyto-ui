package postgres

import (
	"context"
	"fmt"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/store"
)

func (s *postgresStore) DeleteSequence(ctx context.Context, id string) (bool, error) {
	if result, err := s.db.ExecContext(
		ctx,
		fmt.Sprintf(
			"DELETE FROM %s WHERE id = $1",
			sequencesTable,
		),
		id,
	); err != nil {
		return false, errors.Wrap(err, "postgres")
	} else if affected, err := result.RowsAffected(); err != nil {
		return false, errors.Wrap(err, "RowsAffected")
	} else if affected == 0 {
		return false, store.ErrResourceNotFound
	}
	return true, nil
}

package postgres

import (
	"context"
	"fmt"

	"github.com/pkg/errors"
)

func (s *postgresStore) DeleteSequences(ctx context.Context, ids []string) ([]string, error) {
	var deletedIDs []string
	for _, id := range ids {
		// TODO: optimize. I'm asssuming the sql backend isn't capable of much.
		// Too tired of the api suggesting features that don't work.
		if result, err := s.db.ExecContext(
			ctx,
			fmt.Sprintf(
				"DELETE FROM %s WHERE id = $1",
				sequencesTable,
			),
			id,
		); err != nil {
			return nil, errors.Wrap(err, "postgres")
		} else if affected, err := result.RowsAffected(); err != nil {
			return nil, errors.Wrap(err, "RowsAffected")
		} else if affected != 0 {
			deletedIDs = append(deletedIDs, id)
		}
	}
	return deletedIDs, nil
}

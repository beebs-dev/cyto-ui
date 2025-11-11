package postgres

import (
	"context"
	"fmt"

	"github.com/pkg/errors"
)

func (s *postgresStore) DeleteProject(ctx context.Context, id string) error {
	if _, err := s.db.ExecContext(
		ctx,
		fmt.Sprintf(
			"DELETE FROM %s WHERE id = $1",
			projectsTable,
		),
		id,
	); err != nil {
		return errors.Wrap(err, "postgres")
	}
	return nil
}

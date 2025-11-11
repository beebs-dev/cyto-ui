package postgres

import (
	"context"
	"database/sql"
	"fmt"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

func (s *postgresStore) GetSequence(ctx context.Context, id string) (*api.Sequence, error) {
	row := s.db.QueryRowContext(
		ctx,
		fmt.Sprintf(`
			SELECT creator_id, type, data, timestamp, description
			FROM %s
			WHERE id = $1`,
			sequencesTable,
		),
		id,
	)
	if err := row.Err(); err != nil {
		return nil, errors.Wrap(err, "postgres rows")
	}
	sequence := &api.Sequence{ID: id}
	var description sql.NullString
	if err := row.Scan(
		&sequence.CreatorID,
		&sequence.Type,
		&sequence.Data,
		&sequence.Timestamp,
		&description,
	); err != nil {
		return nil, errors.Wrap(err, "scan")
	}
	sequence.Description = description.String
	return sequence, nil
}

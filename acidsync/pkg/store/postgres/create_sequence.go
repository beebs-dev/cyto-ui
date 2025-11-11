package postgres

import (
	"context"
	"database/sql"
	"fmt"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

func (s *postgresStore) CreateSequence(
	ctx context.Context,
	seq *api.Sequence,
) (bool, error) {
	result, err := s.db.ExecContext(
		ctx,
		fmt.Sprintf(`
				INSERT INTO %s AS seqs (
					id,
					creator_id,
					type,
					data,
					timestamp,
					description
				)
				VALUES ($1, $2, $3, $4, $5, $6)
				ON CONFLICT (id) DO UPDATE
				SET (creator_id, type, data, timestamp, description) = (EXCLUDED.creator_id, EXCLUDED.type, EXCLUDED.data, EXCLUDED.timestamp, EXCLUDED.description)
				WHERE seqs.timestamp < $5;`,
			sequencesTable,
		),
		seq.ID,
		seq.CreatorID,
		seq.Type,
		seq.Data,
		seq.Timestamp,
		sql.NullString{
			String: seq.Description,
			Valid:  seq.Description != "",
		},
	)
	if err != nil {
		return false, errors.Wrap(err, "postgres")
	}
	rowsAffected, err := result.RowsAffected()
	if err != nil {
		return false, errors.Wrap(err, "rows affected")
	}
	return rowsAffected > 0, nil
}

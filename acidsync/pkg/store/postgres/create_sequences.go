package postgres

import (
	"context"
	"database/sql"
	"fmt"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

func (s *postgresStore) CreateSequences(
	ctx context.Context,
	seqs []*api.Sequence,
	deleteIDs []string,
) ([]string, error) {
	ctx, cancel := context.WithCancel(ctx)
	defer cancel()
	var changeIDs []string
	var newDeleteIDs []string
	for _, id := range deleteIDs {
		var count int64
		if err := s.db.QueryRowContext(
			ctx,
			fmt.Sprintf(`SELECT COUNT(*) FROM %s WHERE id = $1`, sequencesTable),
			id,
		).Scan(&count); err != nil {
			return nil, errors.Wrap(err, "postgres query row count")
		}
		if count == 0 {
			continue
		}
		changeIDs = append(changeIDs, id)
		newDeleteIDs = append(newDeleteIDs, id)
	}
	var newSeqs []*api.Sequence
	for _, seq := range seqs {
		var timestamp string
		err := s.db.QueryRowContext(
			ctx,
			fmt.Sprintf(`SELECT timestamp FROM %s WHERE id = $1`, sequencesTable),
			seq.ID,
		).Scan(&timestamp)
		if err != nil && err != sql.ErrNoRows {
			return nil, errors.Wrap(err, "postgres query row")
		} else if err == nil && timestamp >= seq.Timestamp {
			continue
		}
		newSeqs = append(newSeqs, seq)
	}
	writeTx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return nil, errors.Wrap(err, "postgres write tx begin")
	}
	for _, id := range newDeleteIDs {
		_, err := writeTx.ExecContext(
			ctx,
			fmt.Sprintf(
				"DELETE FROM %s WHERE id = $1",
				sequencesTable,
			),
			id,
		)
		if err != nil {
			return nil, errors.Wrap(err, "postgres exec delete")
		}
	}
	if err := writeTx.Commit(); err != nil {
		return nil, errors.Wrap(err, "postgres commit write tx")
	}
	for _, seq := range newSeqs {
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
			return nil, errors.Wrap(err, "postgres exec insert")
		}
		rowsAffected, err := result.RowsAffected()
		if err != nil {
			return nil, errors.Wrap(err, "postgres rows affected")
		}
		if rowsAffected > 0 {
			changeIDs = append(changeIDs, seq.ID)
		}
	}
	return changeIDs, nil
}

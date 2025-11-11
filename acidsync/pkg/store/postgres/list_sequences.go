package postgres

import (
	"context"
	"database/sql"
	"fmt"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

func (s *postgresStore) ListSequences(
	ctx context.Context,
	filter string,
) ([]*api.Sequence, error) {
	// TODO: implement filtering logic based on the `filter` parameter.
	query := fmt.Sprintf(`
			SELECT id, creator_id, type, data, timestamp, description
			FROM %s`,
		sequencesTable,
	)
	var args []any
	if filter != "" {
		query += " WHERE id LIKE $1"
		args = append(args, fmt.Sprintf("%s%%", filter))
	}
	rows, err := s.db.QueryContext(
		ctx,
		query,
		args...,
	)
	if err != nil {
		return nil, errors.Wrap(err, "postgres query")
	}
	defer rows.Close()
	var sequences []*api.Sequence
	for rows.Next() {
		sequence := new(api.Sequence)
		var description sql.NullString
		if err := rows.Scan(
			&sequence.ID,
			&sequence.CreatorID,
			&sequence.Type,
			&sequence.Data,
			&sequence.Timestamp,
			&description,
		); err != nil {
			return nil, errors.Wrap(err, "scan")
		}
		sequence.Description = description.String
		sequences = append(sequences, sequence)
	}
	return sequences, nil
}

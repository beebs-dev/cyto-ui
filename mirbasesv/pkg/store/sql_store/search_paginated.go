package sql_store

import (
	"context"
	"time"

	"github.com/pkg/errors"
	"github.com/thavlik/mirbase/pkg/mirbase"
)

func (s *sqlStore) SearchPaginated(ctx context.Context, query string, page, pageSize int) ([]*mirbase.MiRNA, error) {
	ctx, cancel := context.WithTimeout(ctx, time.Minute)
	defer cancel()
	records := []*mirbase.MiRNA{}
	if err := func() error {
		rows, err := s.db.QueryContext(
			ctx,
			`SELECT
  mirna_acc,
  mirna_id,
  highlight(mirna_search, 2, '<b>', '</b>'),
  highlight(mirna_search, 3, '<b>', '</b>'),
  highlight(mirna_search, 4, '<b>', '</b>')
FROM mirna_search($1)
ORDER BY rank
LIMIT $2 OFFSET $3`,
			query,
			pageSize,
			(page-1)*pageSize,
		)
		if err != nil {
			return errors.Wrap(err, "querying mirna")
		}
		defer rows.Close()
		for rows.Next() {
			record := new(mirbase.MiRNA)
			if err := rows.Scan(
				&record.MiRNAAcc,
				&record.MiRNAID,
				&record.Description,
				&record.Sequence,
				&record.Comment,
			); err != nil {
				return errors.Wrap(err, "scanning mirna")
			}
			records = append(records, record)
		}
		if err := rows.Err(); err != nil {
			return errors.Wrap(err, "iterating over rows")
		}
		return nil
	}(); err != nil {
		return nil, errors.Wrap(err, "searching mirna")
	}
	stmt, err := s.db.PrepareContext(
		ctx,
		`SELECT
  auto_mirna,
  previous_mirna_id,
  auto_species,
  dead_flag
FROM mirna WHERE mirna_acc = $1`,
	)
	if err != nil {
		return nil, errors.Wrap(err, "preparing statement")
	}
	defer stmt.Close()
	for _, record := range records {
		if err := stmt.QueryRowContext(ctx, record.MiRNAAcc).Scan(
			&record.AutoMiRNA,
			&record.PreviousMiRNAID,
			&record.AutoSpecies,
			&record.DeadFlag,
		); err != nil {
			return nil, errors.Wrapf(err, "scanning mirna with acc %s", record.MiRNAAcc)
		}
	}
	return records, nil
}

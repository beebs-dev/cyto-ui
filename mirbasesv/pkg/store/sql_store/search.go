package sql_store

import (
	"context"
	"fmt"

	"github.com/pkg/errors"
	"github.com/thavlik/mirbase/pkg/mirbase"
)

func (s *sqlStore) Search(ctx context.Context, query string) ([]*mirbase.MiRNA, error) {
	rows, err := s.db.QueryContext(
		ctx,
		`SELECT
  auto_mirna,
  mirna_acc,
  mirna_id,
  previous_mirna_id,
  description,
  sequence,
  comment,
  auto_species,
  dead_flag
FROM mirna
WHERE mirna_acc = $1
   OR mirna_id LIKE $2
   OR previous_mirna_id LIKE $2
   OR description LIKE $2
   OR sequence LIKE $2
   OR comment LIKE $2`,
		query,
		fmt.Sprintf("%%%s%%", query),
	)
	if err != nil {
		return nil, errors.Wrap(err, "querying mirna")
	}
	defer rows.Close()
	records := []*mirbase.MiRNA{}
	for rows.Next() {
		record := new(mirbase.MiRNA)
		if err := rows.Scan(
			&record.AutoMiRNA,
			&record.MiRNAAcc,
			&record.MiRNAID,
			&record.PreviousMiRNAID,
			&record.Description,
			&record.Sequence,
			&record.Comment,
			&record.AutoSpecies,
			&record.DeadFlag,
		); err != nil {
			return nil, errors.Wrap(err, "scanning mirna")
		}
		records = append(records, record)
	}
	if err := rows.Err(); err != nil {
		return nil, errors.Wrap(err, "iterating over rows")
	}
	return records, nil
}

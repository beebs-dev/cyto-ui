package postgres

import (
	"context"
	"fmt"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

func (s *postgresStore) CreateProject(
	ctx context.Context,
	project *api.Project,
) error {
	ctx, cancel := context.WithCancel(ctx)
	defer cancel()
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return errors.Wrap(err, "postgres tx begin")
	}
	if _, err := tx.ExecContext(
		ctx,
		fmt.Sprintf(`
			INSERT INTO %s (
				id,
				name,
				creator,
				created,
				groupid,
				description
			)
			VALUES ($1, $2, $3, $4, $5, $6)
			ON CONFLICT (id)
			DO UPDATE
			SET (name, groupid, description) = (EXCLUDED.name, EXCLUDED.groupid, EXCLUDED.description)`,
			projectsTable,
		),
		project.ID,
		project.Name,
		project.CreatorID,
		project.Created,
		project.GroupID,
		project.Description,
	); err != nil {
		return errors.Wrap(err, "postgres insert")
	}
	if _, err := tx.ExecContext(
		ctx,
		fmt.Sprintf("DELETE FROM %s WHERE p = $1", projectTagsTable),
		project.ID,
	); err != nil {
		return errors.Wrap(err, "postgres delete")
	}
	for _, tag := range project.Tags {
		if _, err := tx.ExecContext(
			ctx,
			fmt.Sprintf(`
				INSERT INTO %s (id, p, t)
				VALUES ($1, $2, $3)
				ON CONFLICT DO NOTHING`,
				projectTagsTable,
			),
			fmt.Sprintf("%s-%s", project.ID, tag),
			project.ID,
			tag,
		); err != nil {
			return errors.Wrap(err, "postgres tx insert")
		}
	}
	if err := tx.Commit(); err != nil {
		return errors.Wrap(err, "postgres commit tx")
	}
	return nil
}

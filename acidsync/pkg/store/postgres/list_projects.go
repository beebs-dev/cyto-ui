package postgres

import (
	"context"
	"fmt"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
)

func (s *postgresStore) ListProjects(
	ctx context.Context,
) (projects []*api.Project, err error) {
	rows, err := s.db.QueryContext(
		ctx,
		fmt.Sprintf(`
			SELECT id, name, creator, groupid, description
			FROM %s`,
			projectsTable,
		))
	if err != nil {
		return nil, errors.Wrap(err, "postgres")
	}
	defer rows.Close()
	for rows.Next() {
		project := new(api.Project)
		if err := rows.Scan(
			&project.ID,
			&project.Name,
			&project.CreatorID,
			&project.GroupID,
			&project.Description,
		); err != nil {
			return nil, errors.Wrap(err, "scan")
		}
		if err := func() error {
			rows2, err := s.db.QueryContext(
				ctx,
				fmt.Sprintf(`SELECT t FROM %s WHERE p = $1`, projectTagsTable),
				project.ID,
			)
			if err != nil {
				return errors.Wrap(err, "postgres")
			}
			defer rows2.Close()
			for rows2.Next() {
				var tag string
				if err := rows2.Scan(&tag); err != nil {
					return errors.Wrap(err, "scan")
				}
				project.Tags = append(project.Tags, tag)
			}
			return nil
		}(); err != nil {
			return nil, err
		}
		projects = append(projects, project)
	}
	return projects, nil
}

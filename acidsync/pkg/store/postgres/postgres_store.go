package postgres

import (
	"database/sql"

	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/store"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
)

var (
	sequencesTable   = "sequences"
	projectsTable    = "projects"
	projectTagsTable = "project_tags"
)

type postgresStore struct {
	db *sql.DB
}

func NewPostgresStore(db *sql.DB) (store.Store, error) {
	if err := base.CreateTable(db, sequencesTable, []string{
		"id TEXT PRIMARY KEY",
		"creator_id TEXT NOT NULL",
		"type INT NOT NULL",
		"data TEXT NOT NULL",
		"timestamp TEXT NOT NULL",
		"description TEXT",
	}); err != nil {
		return nil, err
	}
	if err := base.CreateTable(db, projectsTable, []string{
		"id TEXT PRIMARY KEY",
		"name TEXT NOT NULL",
		"groupid TEXT NOT NULL",
		"creator TEXT NOT NULL",
		"created BIGINT NOT NULL",
		"description TEXT NOT NULL",
	}); err != nil {
		return nil, err
	}
	if err := base.CreateTable(db, projectTagsTable, []string{
		"id TEXT PRIMARY KEY",
		"p TEXT NOT NULL",
		"t TEXT NOT NULL",
	}); err != nil {
		return nil, err
	}
	return &postgresStore{db}, nil
}

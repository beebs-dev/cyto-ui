package main

import (
	"time"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/cmd/iam"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"

	"github.com/spf13/cobra"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/server"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/store"
	postgres_store "github.com/thavlik/alignmentanalyzer/acidsync/pkg/store/postgres"
)

var serverArgs struct {
	base.ServerOptions
	iam     base.IAMOptions
	gateway base.ServiceOptions
	db      base.DatabaseOptions
}

var serverCmd = &cobra.Command{
	Use: "server",
	PreRunE: func(cmd *cobra.Command, args []string) error {
		base.IAMEnv(&serverArgs.iam, false)
		base.ServerEnv(&serverArgs.ServerOptions)
		base.ServiceEnv("gateway", &serverArgs.gateway)
		base.DatabaseEnv(&serverArgs.db, true)
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		log := base.DefaultLog
		go base.RunMetrics(serverArgs.MetricsPort, log)
		return server.Entry(
			serverArgs.Port,
			iam.InitIAM(&serverArgs.iam, log),
			initStore(&serverArgs.db),
			log,
		)
	},
}

func initStore(opts *base.DatabaseOptions) store.Store {
	switch opts.Driver {
	case base.MongoDriver:
		panic("MongoDB is not supported for acidsync server")
	case base.PostgresDriver:
		s, err := postgres_store.NewPostgresStore(
			base.ConnectPostgres(&opts.Postgres))
		if err != nil {
			panic(errors.Wrap(err, "NewPostgresStore"))
		}
		return s
	default:
		panic(base.Unreachable)
	}
}

func init() {
	base.AddIAMFlags(serverCmd, &serverArgs.iam)
	base.AddServerFlags(serverCmd, &serverArgs.ServerOptions)
	base.AddServiceFlags(serverCmd, "gateway", &serverArgs.gateway, 15*time.Second)
	base.AddDatabaseFlags(serverCmd, &serverArgs.db)
	ConfigureCommand(serverCmd)
}

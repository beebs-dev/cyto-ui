package main

import (
	"github.com/pkg/errors"
	"github.com/spf13/cobra"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/mirbasesv/pkg/server"
	"github.com/thavlik/alignmentanalyzer/mirbasesv/pkg/store/sql_store"
	"github.com/thavlik/mirbase/pkg/store/init_store"
)

const defaultDbPath = "/mirbase.sqlite"

var serverArgs struct {
	port       int
	corsHeader string
	dbPath     string
}

var serverCmd = &cobra.Command{
	Use:  "server",
	Args: cobra.NoArgs,
	PreRunE: func(cmd *cobra.Command, args []string) error {
		base.CheckEnvInt("PORT", &serverArgs.port)
		base.CheckEnv("CORS_HEADER", &serverArgs.corsHeader)
		base.CheckEnv("DB_PATH", &serverArgs.dbPath)
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		db, err := init_store.Open(serverArgs.dbPath, false)
		if err != nil {
			return errors.Wrap(err, "failed to initialize store")
		}
		return server.Entry(
			cmd.Context(),
			serverArgs.port,
			serverArgs.corsHeader,
			sql_store.NewSqlStore(cmd.Context(), db),
			base.DefaultLog,
		)
	},
}

func init() {
	rootCmd.AddCommand(serverCmd)
	serverCmd.PersistentFlags().IntVarP(&serverArgs.port, "port", "p", 80, "http service port")
	serverCmd.Flags().StringVar(&serverArgs.corsHeader, "cors-header", "", "Access-Control-Allow-Origin header")
	serverCmd.Flags().StringVar(&serverArgs.dbPath, "db-path", defaultDbPath, "Path to the database file")
}

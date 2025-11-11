package main

import (
	"time"

	"github.com/spf13/cobra"
	acidsync "github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/base/pkg/cache"
	memorycache "github.com/thavlik/alignmentanalyzer/base/pkg/cache/memory"
	rediscache "github.com/thavlik/alignmentanalyzer/base/pkg/cache/redis"
	"github.com/thavlik/alignmentanalyzer/needlesv/pkg/server"
)

var serverArgs struct {
	port       int
	corsHeader string
	acidSync   base.ServiceOptions
	redis      base.RedisOptions
}

var serverCmd = &cobra.Command{
	Use:  "server",
	Args: cobra.NoArgs,
	PreRunE: func(cmd *cobra.Command, args []string) error {
		base.RedisEnv(&serverArgs.redis, false)
		base.ServiceEnv("acidsync", &serverArgs.acidSync)
		base.CheckEnvInt("PORT", &serverArgs.port)
		base.CheckEnv("CORS_HEADER", &serverArgs.corsHeader)
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		return server.Entry(
			cmd.Context(),
			serverArgs.port,
			serverArgs.corsHeader,
			acidsync.NewAcidSyncClientFromOptions(serverArgs.acidSync),
			initCache(),
			base.DefaultLog,
		)
	},
}

func init() {
	rootCmd.AddCommand(serverCmd)
	base.AddRedisFlags(serverCmd, &serverArgs.redis)
	serverCmd.PersistentFlags().IntVarP(&serverArgs.port, "port", "p", 80, "http service port")
	serverCmd.Flags().StringVar(&serverArgs.corsHeader, "cors-header", "", "Access-Control-Allow-Origin header")
	base.AddServiceFlags(serverCmd, "acidsync", &serverArgs.acidSync, 5*time.Second)
}

func initCache() cache.Cache {
	if serverArgs.redis.IsSet() {
		return initRedisCache()
	}
	return initMemoryCache()
}

func initRedisCache() cache.Cache {
	return rediscache.NewRedisCache(base.ConnectRedis(&serverArgs.redis), "nv")
}

func initMemoryCache() cache.Cache {
	return memorycache.NewMemoryCache(8192)
}

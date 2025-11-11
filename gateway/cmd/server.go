package main

import (
	"time"

	"github.com/spf13/cobra"
	acidsync "github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/base/cmd/iam"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/base/pkg/pubsub"
	memory_pubsub "github.com/thavlik/alignmentanalyzer/base/pkg/pubsub/memory"
	redis_pubsub "github.com/thavlik/alignmentanalyzer/base/pkg/pubsub/redis"
	"github.com/thavlik/alignmentanalyzer/gateway/pkg/server"

	"go.uber.org/zap"
)

var defaultTimeout = 10 * time.Second

var serverArgs struct {
	base.ServerOptions
	adminPort  int
	acidSync   base.ServiceOptions
	iam        base.IAMOptions
	redis      base.RedisOptions
	corsHeader string
}

var serverCmd = &cobra.Command{
	Use: "server",
	PreRunE: func(cmd *cobra.Command, args []string) error {
		base.ServerEnv(&serverArgs.ServerOptions)
		base.IAMEnv(&serverArgs.iam, false)
		base.ServiceEnv("acidsync", &serverArgs.acidSync)
		base.RedisEnv(&serverArgs.redis, false)
		base.CheckEnv("CORS_HEADER", &serverArgs.corsHeader)
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		log := base.DefaultLog
		go base.RunMetrics(serverArgs.MetricsPort, log)
		return server.Entry(
			cmd.Context(),
			serverArgs.Port,
			serverArgs.adminPort,
			iam.InitIAM(&serverArgs.iam, log),
			acidsync.NewAcidSyncClientFromOptions(serverArgs.acidSync),
			initPubSub(log),
			serverArgs.corsHeader,
			log,
		)
	},
}

func initPubSub(log *zap.Logger) pubsub.PubSub {
	if serverArgs.redis.IsSet() {
		return redis_pubsub.NewRedisPubSub(
			base.ConnectRedis(&serverArgs.redis),
			log,
		)
	}
	return memory_pubsub.NewMemoryPubSub(log)
}

func init() {
	base.AddServerFlags(serverCmd, &serverArgs.ServerOptions)
	base.AddRedisFlags(serverCmd, &serverArgs.redis)
	serverCmd.PersistentFlags().IntVar(&serverArgs.adminPort, "admin-port", 8080, "http service port")
	serverCmd.PersistentFlags().StringVar(&serverArgs.corsHeader, "cors-header", "", "Access-Control-Allow-Origin header")
	base.AddIAMFlags(serverCmd, &serverArgs.iam)
	base.AddServiceFlags(serverCmd, "acidsync", &serverArgs.acidSync, defaultTimeout)
	ConfigureCommand(serverCmd)
}

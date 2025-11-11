package server

import (
	"context"

	acidsync "github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/base/pkg/cache"
	"go.uber.org/zap"
)

func Entry(
	ctx context.Context,
	port int,
	corsHeader string,
	acidSync acidsync.AcidSync,
	cache cache.Cache,
	log *zap.Logger,
) error {
	ctx, cancel := context.WithCancel(ctx)
	defer cancel()
	s := NewServer(
		ctx,
		corsHeader,
		acidSync,
		cache,
		log,
	)
	defer s.ShutDown()
	return s.ListenAndServe(port)
}

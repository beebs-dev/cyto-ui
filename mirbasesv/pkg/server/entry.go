package server

import (
	"context"

	"github.com/thavlik/alignmentanalyzer/mirbasesv/pkg/store"
	"go.uber.org/zap"
)

func Entry(
	ctx context.Context,
	port int,
	corsHeader string,
	store store.Store,
	log *zap.Logger,
) error {
	ctx, cancel := context.WithCancel(ctx)
	defer cancel()
	s := NewServer(
		ctx,
		corsHeader,
		store,
		log,
	)
	defer s.ShutDown()
	return s.ListenAndServe(port)
}

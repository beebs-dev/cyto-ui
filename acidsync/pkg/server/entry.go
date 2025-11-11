package server

import (
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/store"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
	"go.uber.org/zap"
)

func Entry(
	port int,
	iam iam.IAM,
	store store.Store,
	log *zap.Logger,
) error {
	base.SignalReady(log)
	return NewServer(
		iam,
		store,
		log,
	).ListenAndServe(port)
}

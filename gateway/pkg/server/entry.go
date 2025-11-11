package server

import (
	"context"
	"encoding/json"

	acidsync "github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
	"github.com/thavlik/alignmentanalyzer/base/pkg/pubsub"
	"github.com/thavlik/alignmentanalyzer/gateway/pkg/api"
	"go.uber.org/zap"
)

var gatewayTopic = "gateway"

func Entry(
	ctx context.Context,
	port int,
	adminPort int,
	iam iam.IAM,
	acidSync acidsync.AcidSync,
	pubSub pubsub.PubSub,
	corsHeader string,
	log *zap.Logger,
) error {
	s := NewServer(
		ctx,
		iam,
		acidSync,
		pubsub.Publisher(pubSub),
		corsHeader,
		log,
	)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	sub, err := pubSub.Subscribe(ctx, gatewayTopic)
	if err != nil {
		return errors.Wrap(err, "pubsub.Subscribe")
	}
	s.spawn(func() {
		defer panic("gateway subscriber returned")
		ch := sub.Messages(ctx)
		defer sub.Cancel(ctx)
		done := ctx.Done()
		for {
			select {
			case <-done:
				return
			case msg, ok := <-ch:
				if !ok {
					return
				}
				var event api.Event
				if err := json.Unmarshal(msg, &event); err != nil {
					panic(errors.Wrap(err, "json.Unmarshal"))
				}
				if err := s.pushEventLocal(event); err != nil {
					panic(errors.Wrap(err, "pushEventLocal"))
				}
			}
		}
	})
	mainErr := make(chan error, 1)
	go func() { mainErr <- s.ListenAndServe(port) }()
	adminErr := make(chan error, 1)
	go func() { adminErr <- s.AdminListenAndServe(adminPort) }()
	base.SignalReady(log)
	select {
	case err := <-mainErr:
		return err
	case err := <-adminErr:
		return err
	}
}

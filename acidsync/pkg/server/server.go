package server

import (
	"errors"
	"fmt"
	"net/http"
	"time"

	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"

	"go.uber.org/zap"

	"github.com/pacedotdev/oto/otohttp"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/store"
)

var (
	errInvalidInput       = errors.New("invalid input")
	errMissingProjectID   = errors.New("missing project id")
	errMissingSubmitterID = errors.New("missing submitter id")
)

type Server struct {
	iam   iam.IAM
	store store.Store
	log   *zap.Logger
}

func NewServer(
	iam iam.IAM,
	store store.Store,
	log *zap.Logger,
) *Server {
	return &Server{
		iam,
		store,
		log,
	}
}

func (s *Server) ListenAndServe(port int) error {
	otoServer := otohttp.NewServer()
	api.RegisterAcidSync(otoServer, s)
	s.log.Info("listening forever", zap.Int("port", port))
	mux := http.NewServeMux()
	mux.Handle("/", otoServer)
	mux.HandleFunc("/healthz", base.HealthHandler)
	mux.HandleFunc("/readyz", base.ReadyHandler)
	return (&http.Server{
		Handler:      mux,
		Addr:         fmt.Sprintf("0.0.0.0:%d", port),
		WriteTimeout: 15 * time.Second,
		ReadTimeout:  15 * time.Second,
	}).ListenAndServe()
}

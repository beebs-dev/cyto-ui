package server

import (
	"context"
	"fmt"
	"net/http"
	"sync"
	"time"

	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/mirbasesv/pkg/store"

	"go.uber.org/zap"
)

type Server struct {
	ctx        context.Context
	cancel     context.CancelFunc
	corsHeader string
	store      store.Store
	wg         *sync.WaitGroup
	log        *zap.Logger
}

func NewServer(
	ctx context.Context,
	corsHeader string,
	store store.Store,
	log *zap.Logger,
) *Server {
	ctx, cancel := context.WithCancel(ctx)
	return &Server{
		ctx:        ctx,
		cancel:     cancel,
		corsHeader: corsHeader,
		store:      store,
		wg:         new(sync.WaitGroup),
		log:        log,
	}
}

func (s *Server) ListenAndServe(
	httpPort int,
) error {
	ctx, cancel := context.WithCancel(s.ctx)
	defer cancel()

	mux := http.NewServeMux()
	mux.HandleFunc("/", base.Handle404(s.log))
	mux.HandleFunc("/healthz", base.Handle200)
	mux.HandleFunc("/readyz", base.ReadyHandler)
	mux.HandleFunc("/db", s.handleGetRecord())
	mux.HandleFunc("/search", s.handleSearchRecords())

	srv := &http.Server{
		Handler:      mux,
		Addr:         fmt.Sprintf("0.0.0.0:%d", httpPort),
		WriteTimeout: 15 * time.Second,
		ReadTimeout:  15 * time.Second,
	}

	// Automatic graceful shutdown cannot occur within the
	// thread pool of the server because it will cause a deadlock.
	// Spawning a stray goroutine to handle shutdown is fine.
	go func() {
		<-ctx.Done()
		_ = srv.Shutdown(ctx)
	}()

	// Signal that the server is ready after a short delay.
	s.spawn(func() {
		select {
		case <-s.ctx.Done():
			return
		case <-time.After(250 * time.Millisecond):
			base.SignalReady(s.log)
		}
	})

	s.log.Info(
		"http server listening forever",
		zap.Int("port", httpPort),
		zap.String("corsHeader", s.corsHeader))

	return srv.ListenAndServe()
}

func (s *Server) ShutDown() {
	s.cancel()
	s.wg.Wait()
}

func (s *Server) spawn(f func()) {
	s.wg.Add(1)
	go func() {
		defer s.wg.Done()
		f()
	}()
}

func (s *Server) handler(
	method string,
	f func(w http.ResponseWriter, r *http.Request) (int, error),
) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", s.corsHeader)
		if r.Method == http.MethodOptions {
			base.AddPreflightHeaders(w)
			w.WriteHeader(http.StatusNoContent)
			return
		}
		if statusCode, err := func() (int, error) {
			if method != "" && r.Method != method {
				w.WriteHeader(http.StatusBadRequest)
				return 0, nil
			}
			return f(w, r)
		}(); err != nil {
			s.log.Error(r.RequestURI, zap.Error(err))
			http.Error(w, err.Error(), statusCode)
		}
	}
}

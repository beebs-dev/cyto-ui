package server

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"sync"
	"time"

	"github.com/gorilla/websocket"
	"github.com/pacedotdev/oto/otohttp"
	acidsync "github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	remoteiam "github.com/thavlik/alignmentanalyzer/base/pkg/iam/api"
	"github.com/thavlik/alignmentanalyzer/base/pkg/pubsub"
	gateway "github.com/thavlik/alignmentanalyzer/gateway/pkg/api"

	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"

	"go.uber.org/zap"
)

type websockMessageHandler func(ctx context.Context, userID string, msg map[string]interface{}, c *websocket.Conn) error

type Server struct {
	ctx        context.Context
	cancel     context.CancelFunc
	iam        iam.IAM
	acidSync   acidsync.AcidSync
	corsHeader string
	subsL      sync.Mutex
	subs       map[string][]*Subscription
	pub        pubsub.Publisher
	wg         *sync.WaitGroup
	log        *zap.Logger
	wsConns    map[string]*websocket.Conn // active websocket connections
	wsConnsL   *sync.Mutex
	wsHandlers map[string]websockMessageHandler
	wsSubs     map[*websocket.Conn][]*Subscription
	wsSubsL    chan struct{}
}

func NewServer(
	ctx context.Context,
	iam iam.IAM,
	acidSync acidsync.AcidSync,
	pub pubsub.Publisher,
	corsHeader string,
	log *zap.Logger,
) *Server {
	ctx, cancel := context.WithCancel(ctx)
	s := &Server{
		ctx,
		cancel,
		iam,
		acidSync,
		corsHeader,
		sync.Mutex{},
		make(map[string][]*Subscription),
		pub,
		new(sync.WaitGroup),
		log,
		make(map[string]*websocket.Conn),
		new(sync.Mutex),
		make(map[string]websockMessageHandler),
		make(map[*websocket.Conn][]*Subscription),
		make(chan struct{}, 1),
	}
	s.setupWebSockHandlers()
	return s
}

func (s *Server) AdminListenAndServe(port int) error {
	otoServer := otohttp.NewServer()
	remoteiam.RegisterRemoteIAM(otoServer, s)
	gateway.RegisterGateway(otoServer, s)
	mux := http.NewServeMux()
	mux.Handle("/", otoServer)
	mux.HandleFunc("/healthz", base.HealthHandler)
	mux.HandleFunc("/readyz", base.ReadyHandler)
	s.log.Info("iam admin listening forever", zap.Int("port", port))
	return (&http.Server{
		Handler:      mux,
		Addr:         fmt.Sprintf("0.0.0.0:%d", port),
		WriteTimeout: 15 * time.Second,
		ReadTimeout:  15 * time.Second,
	}).ListenAndServe()
}

func (s *Server) ListenAndServe(port int) error {
	ctx, cancel := context.WithCancel(s.ctx)
	defer cancel()

	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", base.HealthHandler)
	mux.HandleFunc("/readyz", base.ReadyHandler)
	mux.HandleFunc("/sse", s.handleServerSentEvents())
	mux.HandleFunc("/ws", s.handleWebSock())
	if s.iam != nil {
		mux.HandleFunc("/user/login", s.handleLogin())
		mux.HandleFunc("/user/refresh", s.handleRefreshToken())
		mux.HandleFunc("/user/search", s.handleUserSearch())
		mux.HandleFunc("/user/signout", s.handleSignOut())
		mux.HandleFunc("/user/register", s.handleRegister())
		mux.HandleFunc("/user/resetpassword", s.handleSetPassword())
		mux.HandleFunc("/user/exists", s.handleUserExists())
	}
	mux.HandleFunc("/align", s.handleAlign())
	mux.HandleFunc("/vault/create", s.handleAcidSyncCreateSequence())
	mux.HandleFunc("/vault/delete", s.handleAcidSyncDeleteSequence())
	mux.HandleFunc("/vault/list", s.handleAcidSyncListSequences())
	mux.HandleFunc("/vault/bulk", s.handleAcidSyncBulkUpload())
	s.log.Info("public api listening forever", zap.Int("port", port))
	srv := &http.Server{
		Handler:      mux,
		Addr:         fmt.Sprintf("0.0.0.0:%d", port),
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

func addPreflightHeaders(w http.ResponseWriter) {
	w.Header().Set("Content-Type", "text/plain")
	w.Header().Set("Content-Length", "0")
	w.Header().Set("Access-Control-Max-Age", "1728000")
	w.Header().Set("Access-Control-Allow-Credentials", "true")
	w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
	w.Header().Set("Access-Control-Allow-Headers", "AccessToken,DNT,X-CustomHeader,Keep-Alive,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type")
}

func (s *Server) rbacHandler(
	method string,
	permissions []string,
	f func(userID string, w http.ResponseWriter, r *http.Request) error,
) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if err := func() (err error) {
			w.Header().Set("Access-Control-Allow-Origin", s.corsHeader)
			if r.Method == http.MethodOptions {
				addPreflightHeaders(w)
				w.WriteHeader(http.StatusNoContent)
				return nil
			}
			if method != "" && r.Method != method {
				w.WriteHeader(http.StatusBadRequest)
				return nil
			}
			var userID string
			if permissions != nil {
				// empty slice of permissions checks login
				// without requiring any specific permission
				userID, err = s.rbac(r.Context(), r, permissions)
				if err != nil {
					w.WriteHeader(http.StatusUnauthorized)
					s.log.Error("auth failure",
						zap.String("r.RequestURI", r.RequestURI),
						zap.Error(err))
					return nil
				}
			}
			return f(userID, w, r)
		}(); err != nil {
			w.WriteHeader(http.StatusInternalServerError)
			s.log.Error("handler error",
				zap.String("r.RequestURI", r.RequestURI),
				zap.Error(err))
		}
	}
}

func (s *Server) handler(
	method string,
	f func(w http.ResponseWriter, r *http.Request) error,
) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", s.corsHeader)
		if r.Method == http.MethodOptions {
			addPreflightHeaders(w)
			w.WriteHeader(http.StatusNoContent)
			return
		}
		if err := func() (err error) {
			if method != "" && r.Method != method {
				w.WriteHeader(http.StatusBadRequest)
				return nil
			}
			return f(w, r)
		}(); err != nil {
			w.WriteHeader(http.StatusInternalServerError)
			s.log.Error("handler error",
				zap.Error(err),
				zap.String("r.RequestURI", r.RequestURI))
		}
	}
}

func writeError(
	w http.ResponseWriter,
	code int,
	err error,
) {
	w.WriteHeader(code)
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]string{
		"error": err.Error(),
	})
}

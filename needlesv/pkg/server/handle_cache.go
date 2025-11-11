package server

import (
	"net/http"

	"github.com/pkg/errors"
)

func (s *Server) handleCacheClear() http.HandlerFunc {
	return s.handler(
		http.MethodPost,
		func(w http.ResponseWriter, r *http.Request) (err error) {
			s.log.Debug("clearing cache")
			if err := s.cache.Clear(r.Context()); err != nil {
				return errors.Wrap(err, "cache.Clear")
			}
			return nil
		},
	)
}

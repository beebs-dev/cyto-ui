package server

import (
	"encoding/json"
	"net/http"
	"time"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
	"github.com/thavlik/alignmentanalyzer/needlesv/pkg/needle"
	"go.uber.org/zap"
)

func (s *Server) handleAlign() http.HandlerFunc {
	return s.handler(
		http.MethodPost,
		func(w http.ResponseWriter, r *http.Request) (err error) {
			var req struct {
				needle.Input
				InputA []string `json:"inputA"`
				InputB []string `json:"inputB"`
			}
			reqLog := s.log //.With(zap.String("txid", uuid.New().String()))
			start := time.Now()
			if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
				return err
			}
			reqLog.Debug("received alignment request")
			if len(req.InputA) > 0 {
				req.SeqA, err = s.resolveInputs(r.Context(), req.InputA)
				if err != nil {
					return errors.Wrap(err, "resolve inputA")
				}
			}
			if len(req.InputB) > 0 {
				req.SeqB, err = s.resolveInputs(r.Context(), req.InputB)
				if err != nil {
					return errors.Wrap(err, "resolve inputB")
				}
			}
			reqLog.Debug("resolved sequences, aligning...",
				base.Elapsed(start),
				zap.Strings("inputA", req.InputA),
				zap.Strings("inputB", req.InputB),
				zap.Int("lenA", len(req.SeqA)),
				zap.Int("lenB", len(req.SeqB)))
			result, err := needle.RunWithCache(r.Context(), &req.Input, s.cache, reqLog)
			if err != nil {
				return errors.Wrap(err, "needle")
			}
			reqLog.Debug("processed alignment", base.Elapsed(start))
			return json.NewEncoder(w).Encode(result)
		},
	)
}

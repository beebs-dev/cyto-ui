package server

import (
	"fmt"
	"io"
	"net/http"

	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
)

func (s *Server) handleAlign() http.HandlerFunc {
	return s.rbacHandler(
		http.MethodPost,
		iam.NullPermissions,
		func(userID string, w http.ResponseWriter, r *http.Request) error {
			req, err := http.NewRequestWithContext(
				r.Context(),
				http.MethodPost,
				"http://aa-needlesv:80/align",
				r.Body,
			)
			if err != nil {
				return err
			}
			req.Header.Set("Content-Type", "application/json")
			resp, err := (&http.Client{}).Do(req)
			if err != nil {
				return err
			}
			defer resp.Body.Close()
			if resp.StatusCode != http.StatusOK {
				return fmt.Errorf("needlesv: unexpected status code: %d", resp.StatusCode)
			}
			w.Header().Set("Content-Type", "application/json")
			if _, err := io.Copy(w, resp.Body); err != nil {
				return fmt.Errorf("copy response body: %w", err)
			}
			return nil
		})
}

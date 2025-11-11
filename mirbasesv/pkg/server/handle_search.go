package server

import (
	"fmt"
	"net/http"

	"github.com/pkg/errors"
)

func (s *Server) handleSearchRecords() http.HandlerFunc {
	return s.handler(
		http.MethodGet,
		func(w http.ResponseWriter, r *http.Request) (statusCode int, err error) {
			query := r.URL.Query().Get("q")
			if query == "" {
				return http.StatusBadRequest, fmt.Errorf("missing 'q' (query) parameter")
			}
			s.store.Search(r.Context(), query)
			return http.StatusNotImplemented, errors.New("search records not implemented yet")
			//start := time.Now()
			//records, err := s.store.SearchRecords(r.Context(), query)
			//if err != nil {
			//	return http.StatusInternalServerError, errors.Wrap(err, "store")
			//}
			//mirbase.SortByRelevance(records, query)
			//if err := json.NewEncoder(w).Encode(records); err != nil {
			//	return http.StatusInternalServerError, err
			//}
			//s.log.Debug("searched records",
			//	base.Elapsed(start),
			//	zap.Int("numResults", len(records)),
			//	zap.String("query", query))
			//return http.StatusOK, nil
		},
	)
}

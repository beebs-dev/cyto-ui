package server

import (
	"fmt"
	"net/http"
)

func (s *Server) handleGetRecord() http.HandlerFunc {
	return s.handler(
		http.MethodGet,
		func(w http.ResponseWriter, r *http.Request) (statusCode int, err error) {
			return http.StatusNotImplemented, fmt.Errorf("not implemented")
			//start := time.Now()
			//q := r.URL.Query()
			//var record *mirbase.Record
			//if id := q.Get("id"); id != "" {
			//	return http.StatusNotImplemented, fmt.Errorf("not implemented")
			//} else if accession := q.Get("a"); accession != "" {
			//	return http.StatusNotImplemented, fmt.Errorf("not implemented")
			//} else {
			//	return http.StatusBadRequest, fmt.Errorf("missing 'id' or 'a' (accession #) query parameter")
			//}
			//s.log.Debug("retrieved record",
			//	base.Elapsed(start),
			//	zap.String("id", record.ID),
			//	zap.String("accession", record.Accession),
			//	zap.String("name", record.Name),
			//	zap.String("description", record.Description),
			//)
			//if err := json.NewEncoder(w).Encode(record); err != nil {
			//	return http.StatusInternalServerError, err
			//}
			//return http.StatusOK, nil
		},
	)
}

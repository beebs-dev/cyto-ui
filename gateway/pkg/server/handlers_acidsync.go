package server

import (
	"bufio"
	"context"
	"encoding/json"
	"io"
	"net/http"
	"strings"
	"time"

	gateway "github.com/thavlik/alignmentanalyzer/gateway/pkg/api"

	"github.com/hashicorp/go-multierror"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
	"go.uber.org/zap"
)

func (s *Server) createSequenceBase(
	ctx context.Context,
	userID string,
	seq api.Sequence,
) error {
	_, err := s.acidSync.CreateSequence(ctx, api.CreateSequenceRequest{
		Sequence:    seq,
		SubmitterID: userID,
	})
	if err != nil {
		return errors.Wrap(err, "acidsync")
	}
	return nil
}

type createSeqMessage struct {
	DeleteIDs []string        `json:"d"`
	Sequences []*api.Sequence `json:"s"`
}

func (s *Server) handleAcidSyncCreateSequence() http.HandlerFunc {
	return s.rbacHandler(
		http.MethodPut,
		iam.NullPermissions,
		func(userID string, w http.ResponseWriter, r *http.Request) error {
			var req createSeqMessage
			if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
				return errors.Wrap(err, "decode")
			}
			seqs := req.Sequences
			deleteIDs := req.DeleteIDs
			// Format the timestamp as ISO8601
			now := time.Now().Format(time.RFC3339Nano)
			for _, seq := range seqs {
				seq.CreatorID = userID
				seq.Timestamp = now
				// TODO: ensure RBAC permissions for creating
			}
			result, err := s.acidSync.CreateSequences(r.Context(), api.CreateSequencesRequest{
				Sequences:   seqs,
				SubmitterID: userID,
				DeleteIDs:   deleteIDs,
			})
			if err != nil {
				return errors.Wrap(err, "createSequenceBase")
			}
			var newDeleteIDs []string
			for _, deleteID := range deleteIDs {
				for _, changeID := range result.ChangeIDs {
					if deleteID == changeID {
						newDeleteIDs = append(newDeleteIDs, deleteID)
					}
				}
			}
			var newSeqs []*api.Sequence
			for _, seq := range seqs {
				for _, changeID := range result.ChangeIDs {
					if seq.ID == changeID {
						newSeqs = append(newSeqs, seq)
					}
				}
			}
			payload, err := json.Marshal(&createSeqMessage{
				DeleteIDs: newDeleteIDs,
				Sequences: newSeqs,
			})
			if err != nil {
				return errors.Wrap(err, "marshal sequences")
			}
			body, err := json.Marshal(&gateway.Event{
				ProjectIDs: nil, // TODO
				Type:       "seqs",
				Payload:    string(payload),
			})
			if err != nil {
				return errors.Wrap(err, "marshal event")
			}
			if err := s.pub.Publish(r.Context(), gatewayTopic, body); err != nil {
				return errors.Wrap(err, "pub.Publish")
			}
			return nil
		})
}

func (s *Server) handleAcidSyncDeleteSequence() http.HandlerFunc {
	return s.rbacHandler(
		http.MethodDelete,
		iam.NullPermissions,
		func(userID string, w http.ResponseWriter, r *http.Request) error {
			var req struct {
				IDs []string `json:"ids"` // IDs of sequences to delete
			}
			if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
				return errors.Wrap(err, "decode")
			}
			if len(req.IDs) == 0 {
				return errors.New("missing sequence ID in request")
			}
			s.log.Debug("deleting sequences", zap.Strings("ids", req.IDs))
			// TODO: RBAC to ensure the user has permission to delete a sequence in the project
			result, err := s.acidSync.DeleteSequence(r.Context(), api.DeleteSequenceRequest{
				IDs: req.IDs,
			})
			if err != nil {
				return errors.Wrap(err, "acidsync.DeleteSequence")
			}
			payload, err := json.Marshal(result.ChangeIDs)
			if err != nil {
				return errors.Wrap(err, "marshal deleted sequence IDs")
			}
			body, err := json.Marshal(&gateway.Event{
				ProjectIDs: nil, // TODO
				Type:       "del",
				Payload:    string(payload),
			})
			if err != nil {
				return errors.Wrap(err, "marshal event")
			}
			if err := s.pub.Publish(r.Context(), gatewayTopic, body); err != nil {
				return errors.Wrap(err, "pub.Publish")
			}
			return nil
		})
}

func (s *Server) handleAcidSyncListSequences() http.HandlerFunc {
	return s.rbacHandler(
		http.MethodGet,
		iam.NullPermissions,
		func(userID string, w http.ResponseWriter, r *http.Request) error {
			// TODO: RBAC to ensure the user has permission to list sequences in the project
			resp, err := s.acidSync.ListSequences(r.Context(), api.ListSequencesRequest{})
			if err != nil {
				return errors.Wrap(err, "acidsync.ListSequences")
			}
			if err := json.NewEncoder(w).Encode(resp); err != nil {
				return errors.Wrap(err, "encode response")
			}
			return nil
		})
}

type rawSeq struct {
	id   string //
	desc string //
	body string // all the data
}

func parseNameParts(name string) (id, desc string) {
	if space := strings.IndexAny(name, " \t"); space != -1 {
		return name[:space], name[space:]
	}
	return name, ""
}

func parseRawSeqs(r io.Reader) ([]rawSeq, error) {
	var seqs []rawSeq
	var name, body string
	scanner := bufio.NewScanner(r)
	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if len(line) == 0 {
			continue // skip empty lines
		}
		if line[0] != '>' && line[0] != ';' {
			body += strings.ToUpper(line)
			continue
		}
		// There's no name attached to any sequence data yet.
		if body != "" {
			// Sequence data exists and it's not attached to any name.
			// Default to using an empty name.
			id, desc := parseNameParts(name)
			seqs = append(seqs, rawSeq{id, desc, body})
			// Discard the body for the next sequence.
			body = ""
		}
		// Set the name for the next sequence.
		name = line[1:]
		continue
	}
	if body != "" {
		// Add the last sequence if it exists, which is likely the case
		// because > indicates a new sequence.
		id, desc := parseNameParts(name)
		seqs = append(seqs, rawSeq{id, desc, body})
	}
	return seqs, scanner.Err()
}

func parseRawSeqsAsync(ctx context.Context, r io.Reader, out chan<- *rawSeq, err chan<- error) {
	var name, body string
	scanner := bufio.NewScanner(r)
	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if len(line) == 0 {
			continue // skip empty lines
		}
		if line[0] != '>' && line[0] != ';' {
			body += strings.ToUpper(line)
			continue
		}
		if body != "" {
			id, desc := parseNameParts(name)
			select {
			case <-ctx.Done():
				err <- ctx.Err()
				close(err)
				return
			case out <- &rawSeq{id, desc, body}:
				body = ""
			}
		}
		// Set the name for the next sequence.
		name = line[1:]
		continue
	}
	if body != "" {
		// Add the last sequence if it exists, which is likely the case
		// because > indicates a new sequence.
		id, desc := parseNameParts(name)
		select {
		case <-ctx.Done():
			err <- ctx.Err()
			close(err)
			return
		case out <- &rawSeq{id, desc, body}:
		}
	}
	close(out)
}

func (s *Server) handleAcidSyncBulkUpload() http.HandlerFunc {
	return s.rbacHandler(
		http.MethodPost,
		iam.NullPermissions,
		func(userID string, w http.ResponseWriter, r *http.Request) error {
			seqs := make(chan *rawSeq, 100) // Buffered channel to avoid blocking
			errCh := make(chan error, 1)
			s.spawn(func() {
				parseRawSeqsAsync(r.Context(), r.Body, seqs, errCh)
			})
			var multi error
			for {
				select {
				case <-r.Context().Done():
					return r.Context().Err()
				case err := <-errCh:
					return multierror.Append(
						multi,
						errors.Wrap(err, "failed to parse FASTA sequences"),
					)
				case seq, ok := <-seqs:
					if !ok {
						return multi
					}
					if err := s.createSequenceBase(
						r.Context(),
						userID,
						api.Sequence{
							ID:          seq.id,
							Data:        seq.body,
							Description: seq.desc,
							CreatorID:   userID,
							Type:        0,
						},
					); err != nil {
						multi = multierror.Append(
							multi,
							errors.Wrapf(err, "create sequence '%s' (%d bp) w/ desc '%s'", seq.id, len(seq.body), seq.desc),
						)
					}
				}
			}
		})
}

package server

import (
	"context"
	"encoding/json"

	"github.com/gorilla/websocket"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/gateway/pkg/api"
	"go.uber.org/zap"
)

func (s *Server) PushEvent(
	ctx context.Context,
	req api.Event,
) (*api.Void, error) {
	if len(req.ProjectIDs) == 0 {
		return nil, errors.New("missing projectIDs")
	}
	body, err := json.Marshal(&req)
	if err != nil {
		return nil, errors.Wrap(err, "json")
	}
	if err := s.pub.Publish(
		ctx,
		gatewayTopic,
		body,
	); err != nil {
		return nil, errors.Wrap(err, "publisher.Publish")
	}
	return &api.Void{}, nil
}

func (s *Server) getSubscriptions(projectIDs []string) (subs []*Subscription) {
	s.subsL.Lock()
	defer s.subsL.Unlock()
	for _, projectID := range projectIDs {
		projectSubs, ok := s.subs[projectID]
		if !ok {
			continue
		}
		subs = append(subs, projectSubs...)
	}
	return subs
}

func (s *Server) getActiveConnections() map[string]*websocket.Conn {
	s.wsConnsL.Lock()
	defer s.wsConnsL.Unlock()
	result := make(map[string]*websocket.Conn)
	for k, v := range s.wsConns {
		result[k] = v
	}
	return result
}

func (s *Server) pushEventLocal(req api.Event) error {
	conns := s.getActiveConnections()
	s.log.Debug("pushing event to active connections",
		zap.Int("count", len(conns)),
		zap.String("type", req.Type),
		zap.String("skipConnID", req.SkipConnID))
	for connID, c := range conns {
		if connID == req.SkipConnID {
			continue
		}
		if err := c.WriteJSON(map[string]interface{}{
			"type":    req.Type,
			"payload": req.Payload,
		}); err != nil {
			s.log.Warn("failed to write JSON to websocket connection",
				zap.String("userID", c.RemoteAddr().String()),
				zap.Error(err))
			continue
		}
	}
	//subs := s.getSubscriptions(req.ProjectIDs)
	//for _, sub := range subs {
	//	select {
	//	case sub.ch <- []byte(req.Payload):
	//		continue
	//	default:
	//		// TODO: should we close the subscription here?
	//		s.log.Warn("discarding event due to full stream",
	//			zap.String("userID", sub.userID))
	//	}
	//}
	return nil
}

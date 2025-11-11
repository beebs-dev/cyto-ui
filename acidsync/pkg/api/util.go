package api

import (
	"fmt"

	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
)

func NewAcidSyncClientFromOptions(opts base.ServiceOptions) AcidSync {
	options := NewAcidSyncClientOptions().SetTimeout(opts.Timeout)
	if opts.BasicAuth.Username != "" {
		options.SetBasicAuth(opts.BasicAuth.Username, opts.BasicAuth.Password)
	}
	return NewAcidSyncClient(opts.Endpoint, options)
}

func (s *Sequence) Fasta(includeDescription bool) string {
	if includeDescription && s.Description != "" {
		return fmt.Sprintf(">%s %s\n%s", s.ID, s.Description, s.Data)
	}
	return fmt.Sprintf(">%s\n%s", s.ID, s.Data)
}

package main

import (
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"

	"github.com/spf13/cobra"
)

var createSequenceArgs struct {
	base.ServiceOptions
}

var createSequenceCmd = &cobra.Command{
	Use:     "sequence",
	Aliases: []string{"seq"},
	Args:    cobra.ArbitraryArgs,
	PreRunE: func(cmd *cobra.Command, args []string) error {
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		for _, arg := range args {
			if _, err := api.NewAcidSyncClientFromOptions(
				createSequenceArgs.ServiceOptions,
			).CreateSequence(
				cmd.Context(),
				api.CreateSequenceRequest{
					Sequence: api.Sequence{
						Data: arg,
					},
				},
			); err != nil {
				return err
			}
		}
		return nil
	},
}

func init() {
	createCmd.AddCommand(createSequenceCmd)
	base.AddServiceFlags(createSequenceCmd, "", &createSequenceArgs.ServiceOptions, defaultTimeout)
}

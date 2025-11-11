package main

import (
	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"

	"github.com/spf13/cobra"
)

var deleteChannelArgs struct {
	base.ServiceOptions
}

var deleteSequenceCmd = &cobra.Command{
	Use:     "sequence",
	Aliases: []string{"seq"},
	Args:    cobra.NoArgs,
	PreRunE: func(cmd *cobra.Command, args []string) error {
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		if _, err := api.NewAcidSyncClientFromOptions(
			deleteChannelArgs.ServiceOptions,
		).DeleteSequence(
			cmd.Context(),
			api.DeleteSequenceRequest{},
		); err != nil {
			return err
		}
		return nil
	},
}

func init() {
	deleteCmd.AddCommand(deleteSequenceCmd)
	base.AddServiceFlags(deleteSequenceCmd, "", &deleteChannelArgs.ServiceOptions, defaultTimeout)
}

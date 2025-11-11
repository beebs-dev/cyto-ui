package main

import (
	"encoding/json"
	"fmt"

	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"

	"github.com/spf13/cobra"
)

var listSequencesArgs struct {
	base.ServiceOptions
	filter string
}

var listSequencesCmd = &cobra.Command{
	Use:     "sequences",
	Aliases: []string{"sequence", "seq", "seqs", "s"},
	Args:    cobra.NoArgs,
	RunE: func(cmd *cobra.Command, args []string) error {
		resp, err := api.NewAcidSyncClientFromOptions(
			listSequencesArgs.ServiceOptions,
		).ListSequences(
			cmd.Context(),
			api.ListSequencesRequest{
				Filter: listSequencesArgs.filter,
			},
		)
		if err != nil {
			return err
		}
		body, err := json.MarshalIndent(resp, "", "  ")
		if err != nil {
			return err
		}
		fmt.Println(string(body))
		return nil
	},
}

func init() {
	listCmd.AddCommand(listSequencesCmd)
	base.AddServiceFlags(listSequencesCmd, "", &listSequencesArgs.ServiceOptions, defaultTimeout)
	listSequencesCmd.PersistentFlags().StringVar(&listSequencesArgs.filter, "filter", "", "list only sequences matching the prefix")
}

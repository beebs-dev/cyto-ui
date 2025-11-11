package main

import (
	"encoding/json"
	"fmt"

	"github.com/thavlik/alignmentanalyzer/acidsync/pkg/api"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"

	"github.com/spf13/cobra"
)

var listProjectsArgs struct {
	base.ServiceOptions
	createdBy string
}

var listProjectsCmd = &cobra.Command{
	Use:     "projects",
	Aliases: []string{"project", "proj"},
	Args:    cobra.NoArgs,
	RunE: func(cmd *cobra.Command, args []string) error {
		resp, err := api.NewAcidSyncClientFromOptions(
			listProjectsArgs.ServiceOptions,
		).ListProjects(
			cmd.Context(),
			api.ListProjectsRequest{
				CreatedByUserID: listProjectsArgs.createdBy,
			},
		)
		if err != nil {
			return err
		}
		body, err := json.Marshal(resp)
		if err != nil {
			return err
		}
		fmt.Println(string(body))
		return nil
	},
}

func init() {
	listCmd.AddCommand(listProjectsCmd)
	base.AddServiceFlags(listProjectsCmd, "", &listProjectsArgs.ServiceOptions, defaultTimeout)
	listProjectsCmd.PersistentFlags().StringVar(&listProjectsArgs.createdBy, "created-by", "", "list only projects created by user id")
}

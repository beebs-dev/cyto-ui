package main

import (
	"fmt"

	"github.com/spf13/cobra"
)

var cacheCmd = &cobra.Command{
	Use:  "cache",
	Args: cobra.NoArgs,
	RunE: func(cmd *cobra.Command, args []string) error {
		return fmt.Errorf("please choose a subcommand")
	},
}

func init() {
	rootCmd.AddCommand(cacheCmd)
}

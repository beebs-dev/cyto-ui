package main

import (
	"fmt"
	"io"
	"net/http"
	"time"

	"github.com/pkg/errors"
	"github.com/spf13/cobra"
	"github.com/thavlik/alignmentanalyzer/base/pkg/base"
)

var cacheClearArgs struct {
	base.ServiceOptions
}

var cacheClearCmd = &cobra.Command{
	Use:  "clear",
	Args: cobra.NoArgs,
	PreRunE: func(cmd *cobra.Command, args []string) error {
		base.ServiceEnv("", &cacheClearArgs.ServiceOptions)
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		req, err := http.NewRequestWithContext(
			cmd.Context(),
			http.MethodPost,
			cacheClearArgs.Endpoint+"/cache/clear",
			nil,
		)
		if err != nil {
			return err
		}
		if cacheClearArgs.HasBasicAuth() {
			req.SetBasicAuth(
				cacheClearArgs.BasicAuth.Username,
				cacheClearArgs.BasicAuth.Password,
			)
		}
		resp, err := (&http.Client{
			Timeout: cacheClearArgs.Timeout,
		}).Do(req)
		if err != nil {
			return err
		}
		defer resp.Body.Close()
		if resp.StatusCode != http.StatusOK {
			return fmt.Errorf("unexpected status code %d from %s", resp.StatusCode, req.URL)
		}
		if _, err := io.ReadAll(resp.Body); err != nil {
			return errors.Wrap(err, "reading response body")
		}
		fmt.Println("Cache cleared successfully")
		return nil
	},
}

func init() {
	cacheCmd.AddCommand(cacheClearCmd)
	base.AddServiceFlags(cacheClearCmd, "", &cacheClearArgs.ServiceOptions, 10*time.Second)
}

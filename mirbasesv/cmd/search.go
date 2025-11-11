package main

import (
	"bufio"
	"encoding/json"
	"fmt"
	"os"
	"strings"

	_ "github.com/mattn/go-sqlite3"
	"github.com/spf13/cobra"
	"github.com/thavlik/alignmentanalyzer/mirbasesv/pkg/store/sql_store"
)

var searchArgs struct {
	dbPath   string
	page     int
	pageSize int
}

var searchCmd = &cobra.Command{
	Use:  "search",
	Args: cobra.ArbitraryArgs,
	PreRunE: func(cmd *cobra.Command, args []string) error {
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		store, err := sql_store.InitSqlite(cmd.Context(), searchArgs.dbPath)
		if err != nil {
			return fmt.Errorf("failed to initialize store: %w", err)
		}
		defer store.Close()
		page := searchArgs.page
		for {
			results, err := store.SearchPaginated(
				cmd.Context(),
				strings.Join(args, " "),
				page,
				searchArgs.pageSize,
			)
			if err != nil {
				return fmt.Errorf("failed to search: %w", err)
			}
			if len(results) > searchArgs.pageSize {
				return fmt.Errorf("sanity check failed: expected at most %d results on page %d, got %d", searchArgs.pageSize, page, len(results))
			}
			body, err := json.MarshalIndent(results, "", "  ")
			if err != nil {
				return err
			}
			fmt.Println(string(body))
			if len(results) == 0 {
				break
			}
			fmt.Print("\nPress 'Enter' to continue...")
			bufio.NewReader(os.Stdin).ReadBytes('\n')
			page++
		}
		return nil
	},
}

func init() {
	rootCmd.AddCommand(searchCmd)
	searchCmd.Flags().StringVar(&searchArgs.dbPath, "db-path", defaultDbPath, "Path to the database file")
	searchCmd.Flags().IntVar(&searchArgs.page, "page", 0, "Page number for paginated results")
	searchCmd.Flags().IntVar(&searchArgs.pageSize, "page-size", 5, "Number of results per page")
}

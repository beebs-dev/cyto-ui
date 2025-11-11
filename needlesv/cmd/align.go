package main

import (
	"encoding/json"

	"github.com/pkg/errors"
	"github.com/spf13/cobra"
	"github.com/thavlik/alignmentanalyzer/needlesv/pkg/needle"
)

var alignArgs struct {
	ASeq []string
	BSeq []string
	needle.Input
}

var alignCmd = &cobra.Command{
	Use:  "align",
	Args: cobra.NoArgs,
	PreRunE: func(cmd *cobra.Command, args []string) error {
		return nil
	},
	RunE: func(cmd *cobra.Command, args []string) error {
		alignArgs.Input.SeqA = make([]needle.Sequence, len(alignArgs.ASeq))
		for i, seq := range alignArgs.ASeq {
			alignArgs.Input.SeqA[i] = needle.Sequence{
				ID:   "seqA-" + seq,
				Data: seq,
			}
		}
		alignArgs.Input.SeqB = make([]needle.Sequence, len(alignArgs.BSeq))
		for i, seq := range alignArgs.BSeq {
			alignArgs.Input.SeqB[i] = needle.Sequence{
				ID:   "seqB-" + seq,
				Data: seq,
			}
		}
		result, err := needle.Run(cmd.Context(), &alignArgs.Input, nil)
		if err != nil {
			return errors.Wrap(err, "Run")
		}
		body, err := json.MarshalIndent(result, "", "  ")
		if err != nil {
			return errors.Wrap(err, "json")
		}
		if _, err := cmd.OutOrStdout().Write(body); err != nil {
			return errors.Wrap(err, "write")
		}
		return nil
	},
}

func init() {
	rootCmd.AddCommand(alignCmd)
	alignCmd.Flags().StringArrayVarP(&alignArgs.ASeq, "aseq", "a", []string{"ACGTACGCTATCATGCGTACGACCCCCCCACGCTATCCCCCCCCCCCCCTCTAGT"}, "First sequence(s)")
	alignCmd.Flags().StringArrayVarP(&alignArgs.BSeq, "bseq", "b", []string{"ACTAGCATGCCAGGTTACGTATACCGTGCGTATATATCCCCCCCCCCCTAGTCATG"}, "Second sequence(s)")
	alignCmd.Flags().Float64Var(&alignArgs.GapOpen, "gapopen", 10.0, "Gap open penalty")
	alignCmd.Flags().Float64Var(&alignArgs.GapExtend, "gapextend", 0.5, "Gap extend penalty")
	alignCmd.Flags().Float64Var(&alignArgs.EndOpen, "endopen", 10.0, "End open penalty")
	alignCmd.Flags().Float64Var(&alignArgs.EndExtend, "endextend", 0.5, "End extend penalty")
}

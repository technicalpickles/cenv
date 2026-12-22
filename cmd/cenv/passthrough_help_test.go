package main

import (
	"bytes"
	"strings"
	"testing"
)

// executeRoot runs the root command with args, going through cobra's own
// argument handling, and returns what it wrote to stdout/stderr.
func executeRoot(t *testing.T, args ...string) (string, error) {
	t.Helper()
	var buf bytes.Buffer
	rootCmd.SetOut(&buf)
	rootCmd.SetErr(&buf)
	rootCmd.SetArgs(args)
	t.Cleanup(func() {
		rootCmd.SetOut(nil)
		rootCmd.SetErr(nil)
		rootCmd.SetArgs(nil)
	})
	err := rootCmd.Execute()
	return buf.String(), err
}

func TestPassthroughCommands_Help(t *testing.T) {
	cases := [][]string{
		{"claude", "--help"},
		{"claude", "-h"},
		{"claude", "myenv", "--help"},
		{"claude", "--help", "--", "--model", "opus"},
		{"run", "--help"},
		{"run", "-h"},
		{"exec", "--help"},
		{"exec", "-h"},
		{"exec", "myenv", "--help"},
		{"exec", "myenv", "-h", "--", "true"},
	}
	for _, args := range cases {
		t.Run(strings.Join(args, " "), func(t *testing.T) {
			t.Setenv("CENV_BASE", t.TempDir())

			out, err := executeRoot(t, args...)
			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			want := "cenv " + args[0] + " <name>"
			if !strings.Contains(out, "Usage:") || !strings.Contains(out, want) {
				t.Errorf("output = %q, want usage for %q", out, want)
			}
		})
	}
}

// A help flag after -- belongs to the launched program, so cenv must carry on
// to its own checks (here: the env does not exist) instead of printing usage.
func TestPassthroughCommands_HelpAfterSeparator(t *testing.T) {
	cases := [][]string{
		{"claude", "myenv", "--", "--help"},
		{"claude", "myenv", "--", "-h"},
		{"run", "myenv", "--", "--help"},
		{"exec", "myenv", "--", "some-tool", "--help"},
		{"exec", "myenv", "--", "some-tool", "-h"},
	}
	for _, args := range cases {
		t.Run(strings.Join(args, " "), func(t *testing.T) {
			t.Setenv("CENV_BASE", t.TempDir())

			out, err := executeRoot(t, args...)
			if err == nil || !strings.Contains(err.Error(), `"myenv" not found`) {
				t.Errorf("error = %v, want env not found", err)
			}
			if strings.Contains(out, "Usage:") {
				t.Errorf("printed usage for a help flag after --: %q", out)
			}
		})
	}
}

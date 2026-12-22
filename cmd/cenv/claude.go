// cmd/cenv/claude.go
package main

import (
	"fmt"
	"os"
	"os/exec"
	"syscall"

	"github.com/spf13/cobra"
	"github.com/technicalpickles/cenv/internal/style"
)

var claudeCmd = &cobra.Command{
	Use:   "claude <name> [-- claude-args...]",
	Short: "Launch Claude in an environment",
	Example: `  cenv claude myenv
  cenv claude myenv -- --model opus`,
	Args:               cobra.MinimumNArgs(1),
	DisableFlagParsing: true,
	RunE:               runClaudeE,
}

var runCmd = &cobra.Command{
	Use:   "run <name> [-- claude-args...]",
	Short: "Launch Claude in an environment",
	Example: `  cenv run myenv
  cenv run myenv -- --model opus`,
	Args:               cobra.MinimumNArgs(1),
	DisableFlagParsing: true,
	Deprecated:         "use 'cenv claude' instead",
	RunE:               runClaudeE,
}

// wantsHelp reports whether -h or --help appears before the -- separator.
// Commands that set DisableFlagParsing have to check for this themselves;
// anything after -- belongs to the launched program.
func wantsHelp(args []string) bool {
	for _, a := range args {
		switch a {
		case "--":
			return false
		case "-h", "--help":
			return true
		}
	}
	return false
}

func runClaudeE(cmd *cobra.Command, args []string) error {
	if wantsHelp(args) {
		return cmd.Help()
	}

	name := args[0]

	var claudeArgs []string
	if len(args) > 1 {
		if args[1] != "--" {
			return fmt.Errorf("unexpected argument %q (use -- before claude arguments)", args[1])
		}
		claudeArgs = args[2:]
	}

	// '-- /login' is the recovery path for an env with no auth, so it skips
	// the auth check (the env must still exist and have loadable settings).
	envDir, err := preflightEnvAuth(name, !isLoginRecovery(claudeArgs))
	if err != nil {
		return err
	}

	logf("%s\n", style.Info("Using %q (%s)", name, envDir))

	claudePath, err := exec.LookPath("claude")
	if err != nil {
		return fmt.Errorf("claude not found in PATH")
	}

	environ := os.Environ()
	environ = append(environ, fmt.Sprintf("CLAUDE_CONFIG_DIR=%s", envDir))

	execArgs := append([]string{"claude"}, claudeArgs...)
	return syscall.Exec(claudePath, execArgs, environ)
}

func init() {
	rootCmd.AddCommand(claudeCmd)
	rootCmd.AddCommand(runCmd)
}

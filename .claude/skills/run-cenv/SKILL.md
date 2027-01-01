---
name: run-cenv
description: Build, run, and smoke-test the cenv CLI (manages isolated Claude Code config directories, like virtualenv for Claude Code). Use when asked to run cenv, build it, test it, or verify its subcommands (create/list/path/remove/settings/trust/claude/exec/login/auth) work.
---

cenv is a Go CLI. Build the binary and exercise it directly, or run
`.claude/skills/run-cenv/smoke.sh`, which drives every subcommand in an
isolated sandbox and checks exit codes and output.

All paths below are relative to the repo root.

## Build

Go 1.26.1 is pinned in `mise.toml`. Without mise, any Go toolchain that
satisfies `go.mod` works; drop the `mise exec --` prefix.

```bash
mise install
mise exec -- go build -o cenv ./cmd/cenv
./cenv --help
```

## Run (agent path): smoke script

```bash
bash .claude/skills/run-cenv/smoke.sh ./cenv
# → "== N passed, 0 failed =="
```

It sets `CENV_BASE` to a throwaway temp dir and puts a fake `claude` first on
`PATH`, so it never touches `~/.local/share/cenv`, `~/.claude` or the
keychain, and never starts the real Claude. `auth status --live` and a
logged-in `auth refresh` are the parts it can't cover.

To probe a single subcommand, isolate your shell first:

```bash
export CENV_BASE=$(mktemp -d)
./cenv create demo --bare
./cenv settings merge demo '{"permissions":{"allow":["Bash(ls:*)"]}}'
./cenv settings show demo
rm -rf "$CENV_BASE"
```

Exports don't carry over between separate shell calls. Run the block as one
script, or later commands will use your real envs.

## Test

```bash
mise exec -- go test ./...
mise exec -- go vet ./...
# or: mise run check   (fmt + vet + test, what CI runs)
```

Don't add `-tags keychain` unless you mean to: those tests write to the real
macOS keychain.

## Run (human path)

These need a real login, so leave them to the user:

```bash
cenv create myenv                  # copies the OAuth login from ~/.claude, if there is one
cenv login myenv                   # or sign in fresh, through claude auth login
cenv claude myenv -- -p 'hi'
cenv exec myenv -- <command>       # any other command, with the same config dir
cenv auth status myenv --live      # makes one small paid request
```

`claude`, `exec` and `login` replace the cenv process with the command they
launch, so signals and exit codes come straight from it.

## Gotchas

- **`create` without `--bare` can write to the real keychain.** It copies the
  OAuth token when the source (`~/.claude`, or the env named by `--from`) has
  one, and `cenv remove` doesn't delete that keychain entry.
- **An exported `ANTHROPIC_API_KEY` or `ANTHROPIC_AUTH_TOKEN` counts as
  auth**, so `cenv claude` on a bare env launches Claude instead of failing.
- **`remove` asks for confirmation in a terminal.** Pass `--force` in scripts.
- **`trust` writes to `<env>/.claude.json`**, under
  `projects.<path>.hasTrustDialogAccepted`, so `settings show` won't reflect it.

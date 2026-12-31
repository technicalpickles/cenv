#!/usr/bin/env bash
# Smoke-drives the cenv CLI end-to-end in an isolated sandbox.
# Exercises env lifecycle (create/list/path/remove), settings (get/merge/show),
# trust, auth, and claude/exec/login (error paths and launches).
#
# Does NOT touch ~/.claude or the real macOS keychain: CENV_BASE points at a
# throwaway directory, every env here is created --bare so no OAuth token is
# ever written to the system keychain, and a fake `claude` comes first on PATH.
#
# Usage: .claude/skills/run-cenv/smoke.sh [path-to-cenv-binary]
set -euo pipefail

BIN="${1:-$PWD/cenv}"
if [ ! -x "$BIN" ]; then
  echo "cenv binary not found or not executable at $BIN" >&2
  echo "Build it first: go build -o cenv ./cmd/cenv" >&2
  exit 1
fi

export CENV_BASE="${TMPDIR:-/tmp}/cenv-smoke-$$"
cleanup() { rm -rf "$CENV_BASE" "$CENV_BASE.bin"; }
trap cleanup EXIT
rm -rf "$CENV_BASE"

# cenv counts either of these as auth, which would break the no-auth checks.
unset ANTHROPIC_AUTH_TOKEN ANTHROPIC_API_KEY CENV_LOGIN_FLAGS

# A fake claude that reports "not logged in" and echoes everything else.
mkdir -p "$CENV_BASE.bin"
cat >"$CENV_BASE.bin/claude" <<'SH'
#!/bin/sh
if [ "$1 $2" = "auth status" ]; then echo '{"loggedIn": false}'; exit 1; fi
echo "fake claude: $* in $CLAUDE_CONFIG_DIR"
SH
chmod +x "$CENV_BASE.bin/claude"
export PATH="$CENV_BASE.bin:$PATH"

pass=0
fail=0

# check_exit CMD... -- expects the command to exit 0
check() {
  local desc="$1"; shift
  if "$@" >/tmp/cenv-smoke-out.$$ 2>&1; then
    echo "ok   - $desc"
    pass=$((pass+1))
  else
    echo "FAIL - $desc"
    sed 's/^/       /' /tmp/cenv-smoke-out.$$
    fail=$((fail+1))
  fi
  rm -f /tmp/cenv-smoke-out.$$
}

# check_fail CMD... -- expects the command to exit non-zero
check_fail() {
  local desc="$1"; shift
  if ! "$@" >/tmp/cenv-smoke-out.$$ 2>&1; then
    echo "ok   - $desc (failed as expected)"
    pass=$((pass+1))
  else
    echo "FAIL - $desc (expected non-zero exit, got 0)"
    sed 's/^/       /' /tmp/cenv-smoke-out.$$
    fail=$((fail+1))
  fi
  rm -f /tmp/cenv-smoke-out.$$
}

check_contains() {
  local desc="$1" needle="$2"; shift 2
  local out
  if out=$("$@" 2>&1) && grep -qF "$needle" <<<"$out"; then
    echo "ok   - $desc"
    pass=$((pass+1))
  else
    echo "FAIL - $desc"
    echo "       expected to contain: $needle"
    echo "       got: $out"
    fail=$((fail+1))
  fi
}

echo "== env lifecycle =="
check_contains "list on empty base" "No environments yet" "$BIN" list
check "create --bare demo" "$BIN" create demo --bare
check_fail "create existing name fails" "$BIN" create demo --bare
check_fail "create invalid name fails" "$BIN" create "bad name"
check_contains "list shows demo" "demo" "$BIN" list
check_contains "list --json shows demo" '"name": "demo"' "$BIN" list --json
check_contains "path prints env dir" "$(cd "$CENV_BASE" && pwd)/demo" "$BIN" path demo
check_fail "path on missing env fails" "$BIN" path ghost

echo "== settings =="
check "settings merge writes JSON" "$BIN" settings merge demo '{"permissions":{"allow":["Bash(ls:*)"]}}'
check_contains "settings show reflects merge" '"Bash(ls:*)"' "$BIN" settings show demo
check_contains "settings get dot-path" "Bash(ls:*)" "$BIN" settings get demo permissions.allow

echo "== trust =="
check "trust writes .claude.json" "$BIN" trust demo /tmp/some/workspace
check_contains ".claude.json has trusted path" "/tmp/some/workspace" cat "$CENV_BASE/demo/.claude.json"

echo "== create --from =="
check "create --from clones settings" "$BIN" create demo-clone --from demo
check_contains "clone has source settings" '"Bash(ls:*)"' "$BIN" settings show demo-clone
check "remove demo-clone" "$BIN" remove demo-clone --force
check_fail "remove already-removed env fails" "$BIN" remove demo-clone --force

echo "== claude / exec / login pre-flight =="
check_fail "claude on missing env fails" "$BIN" claude ghost -- -p hi
check_fail "claude on unauthenticated env fails" "$BIN" claude demo -- -p hi
check_fail "run (deprecated alias) on missing env fails" "$BIN" run ghost -- -p hi
check_fail "exec on missing env fails" "$BIN" exec ghost -- true
check_fail "exec on unauthenticated env fails" "$BIN" exec demo -- true
check_fail "exec with missing separator fails" "$BIN" exec demo true
check_fail "login on missing env fails" "$BIN" login ghost
check_contains "claude --help prints usage" "cenv claude <name>" "$BIN" claude --help
check_contains "exec --help prints usage" "cenv exec <name>" "$BIN" exec --help

echo "== auth =="
check_fail "auth status on missing env fails" "$BIN" auth status ghost
check_fail "auth status on unauthenticated env fails" "$BIN" auth status demo
check_fail "auth refresh without names or --all fails" "$BIN" auth refresh
check_contains "auth refresh --all skips unauthenticated envs" "demo: skipped, not logged in" "$BIN" auth refresh --all

echo "== launches with CLAUDE_CONFIG_DIR set =="
check_contains "login runs claude auth login" "fake claude: auth login in $(cd "$CENV_BASE" && pwd)/demo" "$BIN" login demo
check "settings merge adds auth to demo" "$BIN" settings merge demo '{"awsAuthRefresh":{"region":"us-east-1"}}'
check_contains "exec sets CLAUDE_CONFIG_DIR for launched command" "$(cd "$CENV_BASE" && pwd)/demo" "$BIN" exec demo -- printenv CLAUDE_CONFIG_DIR
check_contains "claude passes args through" "fake claude: -p hi in $(cd "$CENV_BASE" && pwd)/demo" "$BIN" claude demo -- -p hi

echo
echo "== $pass passed, $fail failed =="
[ "$fail" -eq 0 ]

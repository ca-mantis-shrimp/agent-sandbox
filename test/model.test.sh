#!/bin/sh
# agent-run refuses a host-side AGENT_MODEL it would not run, before making a workspace.
set -eu
tool=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
code=0
AGENT_RUNS=$tmp AGENT_MODEL=some-other-model AGENT_CLAUDE_MODEL=claude-x "$tool/bin/agent-run" --harness claude --prompt test 2>"$tmp/err" || code=$?
[ "$code" -eq 2 ]
grep -Fq 'AGENT_MODEL=some-other-model does not choose the model (this would run claude-x)' "$tmp/err"
[ -z "$(ls "$tmp")" ] || [ "$(ls "$tmp")" = err ]
echo 'model tests passed'

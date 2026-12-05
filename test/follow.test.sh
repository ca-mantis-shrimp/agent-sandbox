#!/bin/sh
# agent-follow renders every session of a run, pi and Claude alike, in session order.
set -eu
tool=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
run=$tmp/runs/ws
mkdir -p "$run/transcripts" "$run/sessions"
printf '%s\n' '{"n":1,"harness":"pi","model":"m1","read_only":false}' >"$run/sessions/1.json"
printf '%s\n' '{"n":2,"harness":"claude","model":"m2","read_only":true}' >"$run/sessions/2.json"
printf '%s\n' \
  '{"type":"message_end","message":{"role":"user","content":[{"type":"text","text":"brief"}]}}' \
  '{"type":"message_end","message":{"role":"assistant","content":[{"type":"text","text":"Reading\nthe brief"},{"type":"toolCall","name":"read","arguments":{"path":"a"}}]}}' \
  'not json' \
  '{"type":"agent_end"}' >"$run/transcripts/1.jsonl"
printf '%s\n' \
  '{"type":"assistant","message":{"content":[{"type":"thinking","thinking":"x"},{"type":"tool_use","name":"Bash","input":{"command":"ls"}}]}}' \
  '{"type":"result","result":"Verdict: land"}' >"$run/transcripts/2.jsonl"
AGENT_RUNS=$tmp/runs "$tool/bin/agent-follow" --once ws >"$tmp/out"
printf '%s\n' '── session 1: pi m1' 'say   Reading the brief' 'run   read  {"path":"a"}' 'done  ' \
  '── session 2: claude m2 (read-only)' 'run   Bash  {"command":"ls"}' 'done  Verdict: land' >"$tmp/expected"
cmp "$tmp/expected" "$tmp/out"
# A missing run is an error, not an endless wait.
if AGENT_RUNS=$tmp/runs "$tool/bin/agent-follow" --once nope 2>/dev/null; then exit 1; fi
echo 'follow tests passed'

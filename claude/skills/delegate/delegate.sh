#!/usr/bin/env bash
# delegate.sh — route a self-contained task to an executor CLI and print its answer.
#
# Opus is the PLANNER. It writes a complete, self-contained prompt (embedding any
# needed code/context directly), runs this to have another model EXECUTE, then reviews
# the result. The executor sees none of this conversation — the prompt must stand alone.
#
# Usage:
#   delegate.sh <backend> <model|default> "<full self-contained prompt>"
#     backend : gemini | agy
#     model   : a model id, or the word "default" to use the backend's own default
#
#   For the `claude` backend (delegate to a cheaper/faster Claude, e.g. Sonnet 5) do NOT
#   use this script — use Claude Code's Agent tool with a model override. See SKILL.md.
#
# Env knobs (agy only):
#   DELEGATE_AGY_MODE=plan|accept-edits   default: plan (read-only; proposes, doesn't edit)
#   DELEGATE_AGY_AUTO=1                    add --dangerously-skip-permissions (autonomous edits — use with care)
#   DELEGATE_AGY_DIR="/path/a /path/b"     add workspace dir(s)
#
# Exit: 2 = usage error; otherwise the backend CLI's exit code.

set -uo pipefail

BACKEND="${1:-}"
MODEL="${2:-default}"
PROMPT="${3:-}"

if [ -z "$BACKEND" ] || [ -z "$PROMPT" ]; then
  echo "usage: delegate.sh <gemini|agy> <model|default> \"<full self-contained prompt>\"" >&2
  exit 2
fi

# Never read stdin — it can block on a non-tty with no EOF. Embed context in the prompt.
case "$BACKEND" in
  gemini)
    M="$MODEL"; [ "$M" = "default" ] && M="gemini-3.1-pro"
    exec gemini -m "$M" -p "$PROMPT" </dev/null
    ;;
  agy)
    MODE="${DELEGATE_AGY_MODE:-plan}"
    set -- --mode "$MODE" -p "$PROMPT"
    [ "$MODEL" != "default" ] && set -- --model "$MODEL" "$@"
    [ "${DELEGATE_AGY_AUTO:-0}" = "1" ] && set -- --dangerously-skip-permissions "$@"
    if [ -n "${DELEGATE_AGY_DIR:-}" ]; then
      for d in $DELEGATE_AGY_DIR; do set -- --add-dir "$d" "$@"; done
    fi
    exec agy "$@" </dev/null
    ;;
  claude)
    echo "For the 'claude' backend, use Claude Code's Agent tool with a model override — not this script. See SKILL.md." >&2
    exit 2
    ;;
  *)
    echo "unknown backend: '$BACKEND' (use: gemini | agy; for claude use the Agent tool)" >&2
    exit 2
    ;;
esac

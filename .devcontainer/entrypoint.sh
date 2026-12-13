#!/usr/bin/env bash
# Runs at every container start, as the node user, before the command.
# 1. Installs claude-mem into the container's own ~/.claude the first time (it lives in the volume).
# 2. Points claude-mem's summarizer at DeepSeek, so memory work is billed to the same DeepSeek
#    account as the sessions. The key is copied from the read-only key file into the settings
#    file each start, so the key file on the Mac stays the only place it is managed.
set -euo pipefail

if [ ! -d "$HOME/.claude/plugins/cache/thedotmack/claude-mem" ]; then
  echo "First start: installing claude-mem..." >&2
  claude plugin marketplace add thedotmack/claude-mem >/dev/null
  claude plugin install claude-mem@thedotmack >/dev/null
fi

key="$HOME/.config/deepseek/api_key"
if [ -s "$key" ]; then
  f="$HOME/.claude-mem/settings.json"
  mkdir -p "$HOME/.claude-mem"
  [ -s "$f" ] || echo '{}' > "$f"
  jq --rawfile k "$key" '. + {
      CLAUDE_MEM_PROVIDER: "openai-compatible",
      CLAUDE_MEM_OPENAI_COMPAT_BASE_URL: "https://api.deepseek.com/v1",
      CLAUDE_MEM_OPENAI_COMPAT_MODEL: "deepseek-flash",
      CLAUDE_MEM_OPENAI_COMPAT_API_KEY: ($k | gsub("\\s"; "")),
      CLAUDE_MEM_CHROMA_ENABLED: "false"
    }' "$f" > "$f.tmp"
  mv "$f.tmp" "$f"
  chmod 600 "$f"
fi

exec "$@"

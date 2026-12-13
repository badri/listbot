# Setup

Exact steps, in order, for the PDF companion. Each step says what it does and
what to check. Lines marked `[verify]` haven't been run yet; replace them with
what actually happened.

## 1. Claude Code on DeepSeek, for this project only

Goal: `cd listbot && claude` always uses DeepSeek, while `claude` everywhere
else keeps using your Claude subscription.

1. Create a DeepSeek API key at platform.deepseek.com and add a small credit.
2. Save the key to a file only you can read:

   ```bash
   mkdir -p ~/.config/deepseek
   pbpaste > ~/.config/deepseek/api_key   # copy the key first
   chmod 600 ~/.config/deepseek/api_key
   ```

3. Commit `.claude/settings.json` to the repo. It holds no secret:
   - `apiKeyHelper` reads the key from that file each time Claude Code needs
     it. An API key from `apiKeyHelper` takes priority over the subscription
     login, so this project never uses the subscription. `[verify]`
   - `ANTHROPIC_BASE_URL` sends requests to DeepSeek's Anthropic-format API.
   - Every model slot (default, Fable, Opus, Sonnet, Haiku, subagents) points
     at `deepseek-flash`. DeepSeek sends any name starting with `claude-opus`
     to V4 Pro, which costs about 13 times as much, so no slot is left on its
     default.
   - `[1m]` tells Claude Code the model has a one-million-token context window.
   - `CLAUDE_CODE_EFFORT_LEVEL` and `CLAUDE_CODE_AUTO_COMPACT_WINDOW` follow
     DeepSeek's Claude Code guide
     (api-docs.deepseek.com/quick_start/agent_integrations/claude_code).
4. Check: start `claude` in the repo, run `/status`, and confirm the base URL
   and model. Then run one small task that reads a file and runs a command,
   to prove tool use works. `[verify]`

## 2. Beads, for planning and tracking

Beads (`br`, from beads_rust) keeps the task list in the repo, so every
session, human or agent, sees the same plan.

1. Install `br`. `[verify: install command]`
2. In the repo: `br init`. It creates `.beads/` with prefix `listbot`.
3. Commit `.beads/issues.jsonl` and `.beads/config.yaml`. The SQLite files are
   ignored by `.gitignore`; `br` rebuilds them from the JSONL.
4. The loop: write the plan in `docs/PLAN.md`, turn it into beads with
   dependencies, `br ready` to pick the next one, do it, commit, close it.

## 3. claude-mem, for memory across sessions

claude-mem records what happens in each session and loads a short summary at
the start of the next one.

1. Install the plugin. `[verify: install command]`
2. It works in every project once installed; nothing to add to this repo.
3. **Cost catch:** claude-mem compresses sessions with its own model, set in
   `~/.claude-mem/settings.json` (`CLAUDE_MEM_PROVIDER`, `CLAUDE_MEM_MODEL`).
   Out of the box that's Claude Haiku on your subscription, which means part
   of the work runs outside the DeepSeek bill. For a strict $20 receipt,
   switch the provider, or disclose it. `[decide]`

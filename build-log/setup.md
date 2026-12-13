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
   to prove tool use works. Verified day 1: `claude -p` read `AGENTS.md`, ran
   `git log`, and answered correctly in 1.8 seconds on `deepseek-flash[1m]`.
   Claude Code warns `unrecognized_model` for the name; harmless so far.
   Its cost figure (`total_cost_usd`) is priced as a Claude model, so ignore
   it and read cost from DeepSeek's usage page.

## 1b. Run it in a container

Goal: the build sessions don't see your own Claude Code setup (global
settings, plugins, skills, hooks, memory, other projects), and your setup
doesn't see theirs.

- `.devcontainer/Dockerfile`: Node 24, git, ripgrep, Claude Code (pinned
  version) and `br` (checksum-verified release binary). Nothing else.
- `bin/claude-box`: builds the image if needed and starts `claude` in it.
  Extra arguments pass through to `claude`.
- What the container gets from the Mac: the repo at `/listbot`, the DeepSeek key
  file (read-only), and your git name and email for commits. No GitHub
  credentials, so pushing happens from the Mac.
- The container's own home folder (`~/.claude` with its settings, history and
  login state) lives in a Docker volume, `listbot-claude-home`, so it survives
  restarts. Delete the volume to start clean.
- Requires Docker. On a Mac, OrbStack or Docker Desktop.

Run: `bin/claude-box`. Extra arguments go to `claude`, and it works from
scripts too (`bin/claude-box -p "..."`): it only asks Docker for a terminal
when there is one. Verified day 1.

The repo is mounted at `/listbot`, not a generic path like `/work`: tools
name things after the folder (claude-mem's project, the default beads
prefix).

## 2. Beads, for planning and tracking

Beads (`br`, from beads_rust) keeps the task list in the repo, so every
session, human or agent, sees the same plan.

1. `br` 0.7.6 is installed in the container image from the beads_rust GitHub
   release, checked against its published SHA-256.
2. In the container: `br init --prefix listbot`, then
   `br config set issue_prefix listbot` so the prefix lives in
   `.beads/config.yaml` and not only in the database.
3. Commit `.beads/issues.jsonl` and `.beads/config.yaml`. The SQLite files are
   ignored by `.gitignore`; `br` rebuilds them from the JSONL.
4. Gotcha (hit on day 1): a database made by an older `br` on the Mac
   (0.1.34) was refused by 0.7.6 in the container, and the prefix was stored
   only in that database. Fix: one `br` version per repo, the container's.
5. The loop: write the plan in `docs/PLAN.md`, turn it into beads with
   dependencies, `br ready` to pick the next one, do it, commit, close it.

## 3. claude-mem, for memory across sessions

claude-mem records what happens in each session and loads a short summary at
the start of the next one.

It runs inside the container only, with its summarizer on DeepSeek, so memory
work lands on the same bill as the sessions and the Mac's claude-mem never
sees this project.

1. Bun 1.4.5 is installed in the image; claude-mem's background worker runs
   on it.
2. `.devcontainer/entrypoint.sh` runs at every container start:
   - First start only: `claude plugin marketplace add thedotmack/claude-mem`
     and `claude plugin install claude-mem@thedotmack` (17.4.0 on day 1). The
     plugin lands in the volume, so later starts skip this.
   - Every start: writes these into `~/.claude-mem/settings.json`, keeping
     anything else claude-mem stored there:
     - `CLAUDE_MEM_PROVIDER`: `openai-compatible` (claude-mem has a DeepSeek
       preset for this provider)
     - `CLAUDE_MEM_OPENAI_COMPAT_BASE_URL`: `https://api.deepseek.com/v1`
     - `CLAUDE_MEM_OPENAI_COMPAT_MODEL`: `deepseek-flash` (the preset's default
       is `deepseek-chat`)
     - `CLAUDE_MEM_OPENAI_COMPAT_API_KEY`: copied from the key file, so the
       file on the Mac stays the only place the key is managed
     - `CLAUDE_MEM_CHROMA_ENABLED`: `false` (no vector search, no Python)
3. Gotcha (hit on day 1): claude-mem puts its hook launcher in
   `~/.local/bin`, which wasn't on the container's `PATH`. Every hook failed
   with `Executable not found in $PATH: "claude-mem"` and nothing was
   recorded. Fix: `ENV PATH=/home/node/.local/bin:$PATH` in the Dockerfile.
   Find this kind of failure with `claude -p "..." --debug`, then read the
   newest file in `~/.claude/debug/`.
4. Check: after a session, claude-mem's log shows a call to `deepseek-flash`
   through the OpenAI-compatible endpoint and a stored observation (verified
   day 1: 2,651 tokens in, 621 out). One-shot `claude -p` runs exit before
   the end-of-session summary; interactive sessions should produce one.
   `[verify: summary in an interactive session]`
5. The container's Claude Code has no subscription login at all, so anything
   that tries to use Claude instead of DeepSeek fails rather than billing the
   subscription.

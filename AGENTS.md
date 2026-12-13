# Listbot

An agents-first email list tool: subscribers, tags, signup forms, broadcasts,
drip sequences and billing. Agents use it through an API and MCP tools; humans
get a minimal UI. Built in seven days (2026-12-13 to 2026-12-19) for about $20
in total, in public. Domain: listbot.dev.

## Rules

- **Model:** every session runs Claude Code on DeepSeek V4.1 Flash, wired in
  `.claude/settings.json`. Every model slot points at `deepseek-flash`. Never
  map a slot to `deepseek-v4-pro` (about 13x the price).
- **Sessions run in the container:** start them with `bin/claude-box` (see
  `build-log/setup.md`). Run `br` inside the container too: the Mac's `br` is
  an older version and must not touch `.beads/`.
- **No secrets in the repo.** Keys live in files under `~/.config/` or in
  `.dev.vars` (ignored by git). Never print a key.
- **Work from beads.** Plan in `docs/PLAN.md`, turn the plan into beads (`br`),
  do one bead at a time, and commit after each bead with a message that says
  what changed and why. Commit messages are the build timeline, so be specific.
- **Log as you go**, in `build-log/`:
  - `notes.md`: one line per surprise, breakage or decision, with the time.
  - `costs.md`: every cent spent, with the date and what it bought.
  - `setup.md`: exact commands and config a reader would need to repeat a step.
- **Done means it works:** emails land in real inboxes, payments go through,
  no page or API call works without login, and the main flows have tests.

## Decided

- Runtime: Cloudflare Workers + D1.
- Email sending: Amazon SES.
- Payments: Dodo Payments.

## Not decided yet

The application architecture (framework or none, how the API, MCP tools and
UI share code) is planned in `docs/PLAN.md` before any code is written.

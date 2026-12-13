# Listbot

An email list tool built for agents first: subscribers, tags, signup forms,
broadcasts and drip sequences, used through an API and MCP tools, with a small
UI for humans.

It's being built in public in seven days (2026-12-13 to 2026-12-19) for about
$20 in total, with Claude Code running on DeepSeek V4.1 Flash. The story:
[Cloning ConvertKit in 7 Days on a $20 Budget](https://lakshminp.com/2026/12/convertkit-clone-20-dollar-budget/).

**Status:** day 1. Nothing to run yet.

## Follow along

- `build-log/notes.md`: what broke, what surprised me, what I decided.
- `build-log/costs.md`: every cent spent. Running total at the bottom.
- `build-log/setup.md`: exact steps to repeat the setup.
- `AGENTS.md`: the rules every agent session works under.
- The git log is the timeline: one task per commit.

## Work on it with your own agent

Sessions run Claude Code in a container that sees only this repo and a
DeepSeek API key. You need Docker and a DeepSeek key saved at
`~/.config/deepseek/api_key`; then run `bin/claude-box`. Details in
`build-log/setup.md`.

## License

AGPL-3.0. Self-host it and change it freely. If you run a changed version as
a service for others, publish your changes.

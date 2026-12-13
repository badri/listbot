# Notes

One line per surprise, breakage or decision. Format: `YYYY-MM-DD HH:MM  what happened`.

2026-12-13 07:15  Repo created. Name: Listbot (listbot.dev). Model: DeepSeek direct, not DeepInfra (tool use documented on DeepSeek's Anthropic endpoint; cost difference a few dollars).
2026-12-13 07:28  Moved sessions into a container (bin/claude-box). br 0.7.6 in the container refused the Mac br 0.1.34 database; re-initialized beads inside the container.
2026-12-13 16:18  Added claude-mem inside the container, summarizer on DeepSeek via its openai-compatible provider. Worker starts on bun.
2026-12-13 16:37  Bought listbot.dev for $1.00 at Cloudflare. The public search page said $8.20; the signed-in dashboard applied a first-year promo.
2026-12-13 17:21  Topped up DeepSeek with $20. Logged as prepaid credit: build cost counts usage, not top-ups.
2026-12-13 17:34  First real session on DeepSeek in the container: tool use works. claude-mem recorded nothing until ~/.local/bin went on PATH; now it writes observations with deepseek-flash. Mount moved /work -> /listbot so names are right.

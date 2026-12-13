# Claude Code for Listbot, isolated from the host's Claude settings, plugins and memory.
# Only the repo (/listbot) and the DeepSeek key file (read-only) come in from the host.
FROM node:24-bookworm-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends git ca-certificates curl ripgrep jq less procps \
  && rm -rf /var/lib/apt/lists/* \
  && git config --system --add safe.directory /listbot

# Same Claude Code version as the Mac when this was written; bump on purpose, not by accident.
ARG CLAUDE_CODE_VERSION=2.1.346
RUN npm install -g --no-audit --no-fund "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
  && npm cache clean --force && claude --version

# beads_rust (br), checksum-verified release binary.
ARG BR_VERSION=0.7.6
ARG TARGETARCH
RUN set -e; f="br-${BR_VERSION}-linux_${TARGETARCH}.tar.gz"; cd /tmp \
  && curl -fsSLO "https://github.com/Dicklesworthstone/beads_rust/releases/download/v${BR_VERSION}/$f" \
  && curl -fsSLO "https://github.com/Dicklesworthstone/beads_rust/releases/download/v${BR_VERSION}/$f.sha256" \
  && echo "$(cut -d' ' -f1 "$f.sha256")  $f" | sha256sum -c - \
  && mkdir x && tar -xzf "$f" -C x && install -m 0755 "$(find x -type f -name br | head -1)" /usr/local/bin/br \
  && rm -rf /tmp/* && br --version

# Bun runs claude-mem's background worker. claude-mem itself is installed at first start
# (entrypoint.sh), because ~/.claude lives in a volume that would hide anything baked here.
ARG BUN_VERSION=1.4.5
RUN npm install -g --no-audit --no-fund "bun@${BUN_VERSION}" && npm cache clean --force && bun --version

COPY --chmod=0755 entrypoint.sh /usr/local/bin/listbot-entrypoint

USER node
# claude-mem installs its hook launcher here; without it on PATH every hook fails to spawn.
ENV PATH=/home/node/.local/bin:$PATH
WORKDIR /listbot
ENTRYPOINT ["listbot-entrypoint"]

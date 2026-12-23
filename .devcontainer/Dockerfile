FROM node:22-bookworm-slim AS node

# Python 3.13: the 3.14.4 of the dev host crashes at random in the garbage collector.
FROM mcr.microsoft.com/devcontainers/python:3.13-bookworm

ARG BEADS_VERSION=1.3.2
ARG OPENSPEC_VERSION=1.16.0
ARG UV_VERSION=0.13.7
# Matches chromium-1248, the browser of the /mra-qa-ui scripts.
ARG PLAYWRIGHT_VERSION=1.64.0

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# beads, checked against the release's own checksums
RUN set -eu; \
    arch="$(dpkg --print-architecture)"; \
    file="beads_${BEADS_VERSION}_linux_${arch}.tar.gz"; \
    url="https://github.com/gastownhall/beads/releases/download/v${BEADS_VERSION}"; \
    dir="$(mktemp -d)"; cd "$dir"; \
    curl -fsSLO "$url/$file"; \
    curl -fsSL "$url/checksums.txt" | grep "  $file\$" | sha256sum -c -; \
    tar -xzf "$file"; \
    install -m 0755 "$(find . -type f -name bd | head -n 1)" /usr/local/bin/bd; \
    cd /; rm -rf "$dir"

RUN pip install --no-cache-dir "uv==${UV_VERSION}" \
    && npm install -g "@fission-ai/openspec@${OPENSPEC_VERSION}" \
    && npx --yes "playwright@${PLAYWRIGHT_VERSION}" install-deps chromium \
    && rm -rf /root/.npm /var/lib/apt/lists/*

# Same user name and home as on the host, so that absolute paths under the home
# (mods and settings in ~/.claude) hold in the container too.
ARG HOST_USER=pc
ARG HOST_HOME=/home/pc
RUN usermod --login "$HOST_USER" --home "$HOST_HOME" --move-home vscode \
    && groupmod --new-name "$HOST_USER" vscode \
    && rm -f /etc/sudoers.d/vscode \
    && echo "$HOST_USER ALL=(root) NOPASSWD:ALL" > "/etc/sudoers.d/$HOST_USER" \
    && chmod 0440 "/etc/sudoers.d/$HOST_USER"

USER $HOST_USER
# Claude Code lives in the user's own npm prefix, so it can update itself.
ENV NPM_CONFIG_PREFIX=$HOST_HOME/.npm-global
ENV PATH=$HOST_HOME/.npm-global/bin:$PATH
RUN npx --yes "playwright@${PLAYWRIGHT_VERSION}" install chromium \
    && rm -rf "$HOST_HOME/.npm"
RUN npm install -g @anthropic-ai/claude-code \
    && rm -rf "$HOST_HOME/.npm" \
    && mkdir -p "$HOST_HOME/.claude" "$HOST_HOME/.config/gh"

#!/usr/bin/env bash
# Runs on the host before the container is created.
set -euo pipefail
cd "$(dirname "$0")/.."

# Docker creates a missing mount point as root, which would block the clone and
# the host's own virtualenv: make sure both folders exist first.
if [ ! -e iris-app ]; then
  git clone "$(sed -n '/^\[repos\.app\]/,/^\[/s/^remote = "\(.*\)"/\1/p' mra-flow.toml)" iris-app
fi
mkdir -p iris-app/.venv

# Mounted in the container: a bind mount needs it to exist.
mkdir -p "$HOME/.claude"

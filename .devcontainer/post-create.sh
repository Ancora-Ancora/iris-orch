#!/usr/bin/env bash
# Runs once in the container, after it is created.
set -euo pipefail
cd "$(dirname "$0")/.."

# New volumes can belong to root.
sudo chown "$(id -u):$(id -g)" iris-app/.venv "$HOME/.config/gh"

.mra-flow/bin/mra-repo clone
git config core.hooksPath .beads/hooks

# The issues: cloned from refs/dolt/data of origin; an existing database is left as it is.
git config beads.role maintainer
bd bootstrap --yes || echo "warning: issues not downloaded; after 'gh auth login' run 'bd bootstrap'" >&2

[ -x iris-app/.venv/bin/python ] || uv venv --seed --allow-existing --python 3.13 iris-app/.venv
uv pip install --python iris-app/.venv/bin/python -e './iris-app[dev]'

echo
echo "Ready. First time only: run 'gh auth login' to sign in to GitHub."

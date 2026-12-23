#!/usr/bin/env bash
# Runs once in the container, after it is created.
set -euo pipefail
cd "$(dirname "$0")/.."

# New volumes can belong to root.
sudo chown vscode:vscode iris-app/.venv "$HOME/.claude" "$HOME/.config/gh"

.mra-flow/bin/mra-repo clone
git config core.hooksPath .beads/hooks

[ -x iris-app/.venv/bin/python ] || uv venv --seed --allow-existing --python 3.13 iris-app/.venv
uv pip install --python iris-app/.venv/bin/python -e './iris-app[dev]'

echo
echo "Ready. First time only: run 'claude' and 'gh auth login' to sign in."

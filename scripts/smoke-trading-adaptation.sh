#!/usr/bin/env sh
set -eu

required_files="
README.md
pyproject.toml
program.md
program.trading.md
prepare.py
train.py
docs/trading-experiment-loop.md
docs/trading-experiment-sandbox.md
docs/local-setup-smoke-test.md
"

for path in $required_files; do
  if [ ! -f "$path" ]; then
    echo "missing: $path" >&2
    exit 1
  fi
done

grep -q "single NVIDIA GPU" README.md
grep -q "uv sync" docs/local-setup-smoke-test.md
grep -q "propose -> validate scope" docs/trading-experiment-loop.md
grep -q "Allowed Edit Scopes" docs/trading-experiment-sandbox.md
grep -q "Trading Autoresearch Program" program.trading.md

echo "ok: trading adaptation smoke check passed"

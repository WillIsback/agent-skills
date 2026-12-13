#!/usr/bin/env bash
# Runs every repository test; non-zero exit code if any fails.
cd "$(dirname "$0")" || exit 1
status=0
for t in test_*.sh; do
  bash "$t" || status=1
done
exit "$status"

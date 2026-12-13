#!/usr/bin/env bash
# Small assertions for the repository's bash tests.
PASS=0
FAIL=0
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

_ok() { PASS=$((PASS + 1)); }
_ko() { FAIL=$((FAIL + 1)); printf '  FAIL %s\n' "$1" >&2; [ -n "${2:-}" ] && printf '    %s\n' "$2" >&2; }

assert_eq() { # expected actual name
  if [ "$1" = "$2" ]; then _ok; else _ko "$3" "expected \"$1\", got \"$2\""; fi
}
assert_contains() { # needle text name
  case "$2" in *"$1"*) _ok ;; *) _ko "$3" "\"$1\" missing from \"$2\"" ;; esac
}
assert_empty() { # text name
  if [ -z "$1" ]; then _ok; else _ko "$2" "non-empty output: \"$1\""; fi
}
finish() {
  printf '%s: %d passed, %d failed\n' "$(basename "$0")" "$PASS" "$FAIL"
  [ "$FAIL" -eq 0 ]
}

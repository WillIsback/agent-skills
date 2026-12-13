#!/usr/bin/env bash
# codebase-reduction script: measures a small repository, read-only.
source "$(dirname "$0")/lib.sh"
SCRIPT="$REPO_ROOT/skills/codebase-reduction/scripts/reduction.py"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

git -C "$tmp" init -q
mkdir -p "$tmp/src" "$tmp/tests"
printf 'export const a = 1;\n\nexport function b() {\n  return a;\n}\n' > "$tmp/src/app.ts"
printf 'fn f() {}\nfn g() {}\n#[cfg(test)]\nmod tests {\n  fn t() {}\n}\n' > "$tmp/src/lib.rs"
printf 'import { b } from "../src/app";\nb();\n' > "$tmp/tests/app.test.ts"
git -C "$tmp" add -A && git -C "$tmp" -c user.name=t -c user.email=t@t commit -qm init

sortie="$(python3 -I "$SCRIPT" mesurer "$tmp" --seuil 3)"
# app.ts: 4 production lines; lib.rs: 2 production, 4 inline tests; app.test.ts: 2 test lines.
assert_contains "production 6  tests 6" "$sortie" "mesurer: production and tests (inline Rust tests included)"
assert_contains "4 src/app.ts" "$sortie" "mesurer: file above the threshold"
assert_empty "$(git -C "$tmp" status --short)" "mesurer: the repository is not modified"

erreur="$(python3 -I "$SCRIPT" candidats "$tmp" 2>&1)"
assert_contains "codegraph init" "$erreur" "candidats: missing index reported"

finish

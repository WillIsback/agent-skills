#!/usr/bin/env bash
# Script de codebase-reduction : mesure sur un petit dépôt et lecture seule.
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
# app.ts : 4 lignes de prod ; lib.rs : 2 de prod, 4 de tests inline ; app.test.ts : 2 de tests.
assert_contains "production 6  tests 6" "$sortie" "mesurer : production et tests (tests Rust inline compris)"
assert_contains "4 src/app.ts" "$sortie" "mesurer : fichier au-delà du seuil"
assert_empty "$(git -C "$tmp" status --short)" "mesurer : le dépôt n'est pas modifié"

erreur="$(python3 -I "$SCRIPT" candidats "$tmp" 2>&1)"
assert_contains "codegraph init" "$erreur" "candidats : index absent signalé"

finish

#!/usr/bin/env bash
# The directory/ subfolder (plugin published on the Claude directory) is a
# chosen subset of the skills in skills/. Each skill in it must: be an exact
# copy of the one in skills/, exist at the root, and contain no restricted
# file (otherwise a Verified organization is required).
# Inclusion is deliberate: a clean skill may stay out of directory/.
source "$(dirname "$0")/lib.sh"

DIR="$REPO_ROOT/directory"

if [ ! -d "$DIR/skills" ]; then
  _ko "directory/skills missing"
  finish
  exit
fi

for d in "$DIR"/skills/*/; do
  [ -d "$d" ] || continue
  s="$(basename "$d")"

  # 1. The skill must exist at the root.
  if [ -d "$REPO_ROOT/skills/$s" ]; then _ok; else _ko "$s: in directory/ but missing from skills/"; continue; fi

  # 2. SKILL.md identical to the root one (no drift).
  if diff -q "$REPO_ROOT/skills/$s/SKILL.md" "$d/SKILL.md" >/dev/null 2>&1; then _ok; else _ko "$s: directory/skills/$s/SKILL.md drifted from skills/$s/SKILL.md"; fi

  # 3. No non-Markdown file in the directory/ copy.
  assert_empty "$(find "$d" -type f ! -name '*.md')" "$s: non-Markdown file in directory/skills/$s"

  # 4. The root skill itself must be 100 % Markdown: a skill with scripts
  #    does not belong in directory/ without a Verified organization.
  assert_empty "$(find "$REPO_ROOT/skills/$s" -type f ! -name '*.md')" "$s: restricted skill, remove it from directory/ (Verified org required)"
done

# 5. The directory plugin icon must be identical to the root one.
if diff -q "$REPO_ROOT/.claude-plugin/icon.png" "$DIR/.claude-plugin/icon.png" >/dev/null 2>&1; then
  _ok
else
  _ko "icon: directory/.claude-plugin/icon.png differs from .claude-plugin/icon.png"
fi

finish

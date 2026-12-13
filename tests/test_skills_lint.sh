#!/usr/bin/env bash
# Structure of every skill in the repository.
source "$(dirname "$0")/lib.sh"

for d in "$REPO_ROOT"/skills/*/; do
  [ -f "$d/SKILL.md" ] && _ok || _ko "$(basename "$d"): SKILL.md missing"
done

for skill_md in "$REPO_ROOT"/skills/*/SKILL.md; do
  dir="$(dirname "$skill_md")"; skill="$(basename "$dir")"
  if [ "$(head -n1 "$skill_md")" = "---" ]; then _ok; else _ko "$skill: frontmatter missing"; continue; fi
  fm="$(awk 'NR==1{next} /^---$/{exit} {print}' "$skill_md")"
  name="$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -n1)"
  desc="$(printf '%s\n' "$fm" | sed -n 's/^description:[[:space:]]*//p' | head -n1)"
  assert_eq "$skill" "$name" "$skill: name = folder name"
  [ -n "$desc" ] && _ok || _ko "$skill: empty description"
  len="$(printf '%s' "$desc" | wc -m)"
  [ "$len" -le 1024 ] && _ok || _ko "$skill: description too long ($len > 1024)"
  # references/… and assets/… paths cited in the skill must exist.
  # An "<other-skill>/" prefix points to a file of another skill in the repository.
  while IFS= read -r ref; do
    prefix="${ref%%/*}"
    if [ -d "$REPO_ROOT/skills/$prefix" ] && [[ "$ref" == "$prefix"/references/* || "$ref" == "$prefix"/assets/* ]]; then
      target="$REPO_ROOT/skills/$ref"
    else
      target="$dir/${ref#*/}"; [[ "$ref" == references/* || "$ref" == assets/* ]] && target="$dir/$ref"
    fi
    [ -e "$target" ] && _ok || _ko "$skill: $ref cited but missing"
  done < <(grep -rhoE '([a-z0-9-]+/)?(references|assets)/[A-Za-z0-9_.-]+\.(md|sh|json)' "$dir" | sort -u)
  if grep -rqE '\b(TODO|TBD)\b' "$dir"; then _ko "$skill: contains TODO or TBD"; else _ok; fi
done

finish

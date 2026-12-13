#!/usr/bin/env bash
# UserPromptSubmit hook: detects an OpenClassrooms project in the prompt
# ("OC" uppercase and standalone, or "openclassroom(s)") and asks to invoke
# the oc-project skill. Writes nothing otherwise. Never blocks (exit 0).
set -u

prompt="$(jq -r '.prompt // ""' 2>/dev/null || true)"

detecte=0
# Standalone "OC", case-sensitive; "/" excluded on the left to ignore URLs.
if [[ "$prompt" =~ (^|[^[:alnum:]_/])OC([^[:alnum:]_]|$) ]]; then
  detecte=1
elif printf '%s' "$prompt" | grep -qiE 'openclassrooms?'; then
  detecte=1
fi

if [ "$detecte" -eq 1 ]; then
  jq -n '{hookSpecificOutput: {hookEventName: "UserPromptSubmit",
    additionalContext: "OpenClassrooms project detected: invoke the oc-project skill (it resumes the project where it left off)."}}'
fi
exit 0

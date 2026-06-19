#!/bin/bash
set -euo pipefail

if ! command -v jq &>/dev/null; then
  echo "BLOCKED: jq is not installed. Cannot verify command safety." >&2
  exit 2
fi

INPUT=$(cat)

if [ -z "$INPUT" ]; then
  echo "BLOCKED: empty input. Cannot verify command safety." >&2
  exit 2
fi

if ! COMMAND=$(echo "$INPUT" | jq -re '.tool_input.command'); then
  echo "BLOCKED: failed to parse input JSON. Cannot verify command safety." >&2
  exit 2
fi

if [ -z "$COMMAND" ]; then
  echo "BLOCKED: parsed command is empty. Cannot verify command safety." >&2
  exit 2
fi

DANGEROUS_PATTERNS=(
  "git push"
  "git reset --hard"
  "git clean -fd"
  "git clean -f"
  "git branch -D"
  "git checkout \."
  "git restore \."
  "push --force"
  "reset --hard"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches dangerous pattern '$pattern'. The user has prevented you from doing this." >&2
    exit 2
  fi
done

exit 0

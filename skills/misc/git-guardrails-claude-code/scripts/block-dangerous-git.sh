#!/usr/bin/env bash
set -euo pipefail

INPUT=$(cat)

if ! COMMAND=$(printf '%s' "$INPUT" | jq -r '.tool_input.command' 2>/dev/null) \
   || [ -z "$COMMAND" ] || [ "$COMMAND" = "null" ]; then
  echo "BLOCKED: could not parse command from hook input. Failing closed." >&2
  exit 2
fi

DANGEROUS_PATTERNS=(
  "git push"
  "git reset --hard"
  "git clean -fd"
  "git clean -f"
  "git branch -D"
  "git checkout \."
  "git checkout -- \."
  "git restore \."
  "git restore -- \."
  "push --force"
  "reset --hard"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if printf '%s' "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches dangerous pattern '$pattern'. The user has prevented you from doing this." >&2
    exit 2
  fi
done

exit 0

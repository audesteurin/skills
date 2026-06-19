#!/usr/bin/env bats

# Tests for skills/misc/git-guardrails-claude-code/scripts/block-dangerous-git.sh

REPO="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SCRIPT="$REPO/skills/misc/git-guardrails-claude-code/scripts/block-dangerous-git.sh"

make_input() {
  # Build the JSON that Claude Code pipes into the hook
  printf '{"tool_input":{"command":"%s"}}' "$1"
}

@test "allows safe git commands (git status)" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git status"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 0 ]
}

@test "allows safe git commands (git diff)" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git diff"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 0 ]
}

@test "allows safe git commands (git log)" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git log --oneline"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 0 ]
}

@test "allows safe git commands (git add)" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git add file.txt"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 0 ]
}

@test "allows safe git commands (git commit)" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git commit -m fix"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 0 ]
}

@test "blocks git push" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git push origin main"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocks git reset --hard" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git reset --hard HEAD~1"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocks git clean -fd" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git clean -fd"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocks git clean -f" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git clean -f"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocks git branch -D" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git branch -D feature"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocks git checkout ." {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git checkout ."}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocks git restore ." {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git restore ."}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocks push --force" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git push --force origin main"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocks reset --hard even without git prefix" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"reset --hard HEAD"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"BLOCKED"* ]]
}

@test "blocked output includes the offending command" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git push origin main"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"git push origin main"* ]]
}

@test "blocked output includes the matched pattern" {
  run bash -c 'echo '"'"'{"tool_input":{"command":"git push origin main"}}'"'"' | bash '"$SCRIPT"''
  [ "$status" -eq 2 ]
  [[ "$output" == *"git push"* ]]
}

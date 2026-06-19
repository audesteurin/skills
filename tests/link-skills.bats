#!/usr/bin/env bats

# Tests for scripts/link-skills.sh

REPO="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SCRIPT="$REPO/scripts/link-skills.sh"

setup() {
  export TMPDIR="${BATS_TMPDIR:-/tmp}"
  FAKE_HOME="$(mktemp -d "$TMPDIR/link-skills-home.XXXXXX")"
  export HOME="$FAKE_HOME"
}

teardown() {
  rm -rf "$FAKE_HOME"
}

@test "link-skills.sh creates ~/.claude/skills directory" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]
  [ -d "$FAKE_HOME/.claude/skills" ]
}

@test "link-skills.sh symlinks each non-deprecated skill" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  # At least one symlink should exist
  local count
  count=$(find "$FAKE_HOME/.claude/skills" -maxdepth 1 -type l | wc -l)
  [ "$count" -gt 0 ]
}

@test "link-skills.sh skips deprecated skills" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  # Grab deprecated skill folder names
  for deprecated_dir in "$REPO"/skills/deprecated/*/; do
    [ -d "$deprecated_dir" ] || continue
    name="$(basename "$deprecated_dir")"
    [ ! -e "$FAKE_HOME/.claude/skills/$name" ]
  done
}

@test "link-skills.sh symlinks point to correct source directories" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  for link in "$FAKE_HOME/.claude/skills"/*/; do
    [ -L "${link%/}" ] || continue
    target="$(readlink -f "${link%/}")"
    # Target must be inside the repo's skills/ tree
    [[ "$target" == "$REPO/skills/"* ]]
    # Target must contain a SKILL.md
    [ -f "$target/SKILL.md" ]
  done
}

@test "link-skills.sh is idempotent" {
  bash "$SCRIPT"
  local first_count
  first_count=$(find "$FAKE_HOME/.claude/skills" -maxdepth 1 -type l | wc -l)

  bash "$SCRIPT"
  local second_count
  second_count=$(find "$FAKE_HOME/.claude/skills" -maxdepth 1 -type l | wc -l)

  [ "$first_count" -eq "$second_count" ]
}

@test "link-skills.sh fails when ~/.claude/skills is a symlink into the repo" {
  mkdir -p "$FAKE_HOME/.claude"
  ln -sfn "$REPO/skills" "$FAKE_HOME/.claude/skills"

  run bash "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"error"* ]]
}

#!/usr/bin/env bats

# Tests for scripts/list-skills.sh

REPO="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SCRIPT="$REPO/scripts/list-skills.sh"

@test "list-skills.sh exits successfully" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]
}

@test "list-skills.sh outputs only SKILL.md paths" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  while IFS= read -r line; do
    [[ "$line" == *"/SKILL.md" ]]
  done <<< "$output"
}

@test "list-skills.sh output is sorted" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  local sorted
  sorted="$(echo "$output" | sort)"
  [ "$output" = "$sorted" ]
}

@test "list-skills.sh finds skills in all bucket folders" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  [[ "$output" == *"skills/engineering/"* ]]
  [[ "$output" == *"skills/productivity/"* ]]
  [[ "$output" == *"skills/misc/"* ]]
}

@test "list-skills.sh paths are relative (no leading ./)" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  while IFS= read -r line; do
    [[ "$line" != "./"* ]]
  done <<< "$output"
}

@test "list-skills.sh includes deprecated skills" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  [[ "$output" == *"skills/deprecated/"* ]]
}

@test "list-skills.sh excludes node_modules" {
  # Create a fake node_modules SKILL.md
  local nm_dir="$REPO/node_modules/fake-skill"
  mkdir -p "$nm_dir"
  echo "# Fake" > "$nm_dir/SKILL.md"

  run bash "$SCRIPT"
  rm -rf "$REPO/node_modules"

  [ "$status" -eq 0 ]
  [[ "$output" != *"node_modules"* ]]
}

@test "list-skills.sh count matches actual SKILL.md files" {
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]

  local script_count
  script_count=$(echo "$output" | wc -l)

  local find_count
  find_count=$(cd "$REPO" && find . -name SKILL.md -not -path '*/node_modules/*' | wc -l)

  [ "$script_count" -eq "$find_count" ]
}

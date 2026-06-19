#!/usr/bin/env bats

# Tests for .claude-plugin/plugin.json validity and consistency

REPO="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
PLUGIN_JSON="$REPO/.claude-plugin/plugin.json"

@test "plugin.json exists" {
  [ -f "$PLUGIN_JSON" ]
}

@test "plugin.json is valid JSON" {
  run jq empty "$PLUGIN_JSON"
  [ "$status" -eq 0 ]
}

@test "plugin.json has a name field" {
  run jq -e '.name' "$PLUGIN_JSON"
  [ "$status" -eq 0 ]
  [ -n "$output" ]
}

@test "plugin.json has a skills array" {
  run jq -e '.skills | type == "array"' "$PLUGIN_JSON"
  [ "$status" -eq 0 ]
  [ "$output" = "true" ]
}

@test "plugin.json skills array is non-empty" {
  run jq -e '.skills | length > 0' "$PLUGIN_JSON"
  [ "$status" -eq 0 ]
  [ "$output" = "true" ]
}

@test "every plugin.json skill path points to an existing directory" {
  local missing=""
  while IFS= read -r skill_path; do
    local full="$REPO/$skill_path"
    if [ ! -d "$full" ]; then
      missing="$missing $skill_path"
    fi
  done < <(jq -r '.skills[]' "$PLUGIN_JSON")
  if [ -n "$missing" ]; then echo "Paths not found:$missing" >&2; return 1; fi
}

@test "every plugin.json skill directory contains a SKILL.md" {
  local missing=""
  while IFS= read -r skill_path; do
    local full="$REPO/$skill_path/SKILL.md"
    if [ ! -f "$full" ]; then
      missing="$missing $skill_path"
    fi
  done < <(jq -r '.skills[]' "$PLUGIN_JSON")
  if [ -n "$missing" ]; then echo "Missing SKILL.md:$missing" >&2; return 1; fi
}

@test "plugin.json has no duplicate entries" {
  local total
  total=$(jq '.skills | length' "$PLUGIN_JSON")
  local unique
  unique=$(jq '.skills | unique | length' "$PLUGIN_JSON")
  [ "$total" -eq "$unique" ]
}

@test "plugin.json skill paths use relative ./ prefix" {
  local bad=""
  while IFS= read -r skill_path; do
    if [[ "$skill_path" != "./"* ]]; then
      bad="$bad $skill_path"
    fi
  done < <(jq -r '.skills[]' "$PLUGIN_JSON")
  if [ -n "$bad" ]; then echo "Paths missing ./ prefix:$bad" >&2; return 1; fi
}

@test "plugin.json only references promoted buckets (engineering, productivity, misc)" {
  local bad=""
  while IFS= read -r skill_path; do
    case "$skill_path" in
      ./skills/engineering/*|./skills/productivity/*|./skills/misc/*) ;;
      *) bad="$bad $skill_path" ;;
    esac
  done < <(jq -r '.skills[]' "$PLUGIN_JSON")
  if [ -n "$bad" ]; then echo "Non-promoted paths in plugin.json:$bad" >&2; return 1; fi
}

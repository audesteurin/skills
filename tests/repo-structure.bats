#!/usr/bin/env bats

# Structural / consistency tests enforcing the rules in CLAUDE.md:
#
# 1. Every skill in engineering/, productivity/, or misc/ must have a reference
#    in the top-level README.md AND an entry in .claude-plugin/plugin.json.
# 2. Skills in personal/, in-progress/, or deprecated/ must NOT appear in either.
# 3. Each skill entry in the top-level README.md must link the skill name to its SKILL.md.
# 4. Each bucket folder has a README.md listing every skill with a one-line
#    description, with the skill name linked to its SKILL.md.
# 5. Every skill directory contains a SKILL.md file.

REPO="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
TOP_README="$REPO/README.md"
PLUGIN_JSON="$REPO/.claude-plugin/plugin.json"

# Helper: list skill directory names in a given bucket
skills_in_bucket() {
  local bucket="$1"
  local dir="$REPO/skills/$bucket"
  [ -d "$dir" ] || return 0
  for d in "$dir"/*/; do
    [ -d "$d" ] || continue
    basename "$d"
  done
}

# --- Rule: every skill dir has a SKILL.md ---

@test "every skill directory contains a SKILL.md" {
  local missing=""
  for bucket in engineering productivity misc personal in-progress deprecated; do
    for d in "$REPO/skills/$bucket"/*/; do
      [ -d "$d" ] || continue
      if [ ! -f "$d/SKILL.md" ]; then
        missing="$missing $(basename "$d") in $bucket"
      fi
    done
  done
  if [ -n "$missing" ]; then echo "Missing SKILL.md:$missing" >&2; return 1; fi
}

# --- Rule: promoted skills (engineering, productivity, misc) appear in top README ---

@test "promoted skills are referenced in top-level README.md" {
  local missing=""
  for bucket in engineering productivity misc; do
    for skill in $(skills_in_bucket "$bucket"); do
      if ! grep -q "$skill" "$TOP_README"; then
        missing="$missing $bucket/$skill"
      fi
    done
  done
  if [ -n "$missing" ]; then echo "Not in top-level README:$missing" >&2; return 1; fi
}

# --- Rule: promoted skill entries in top README link to SKILL.md ---

@test "top-level README links each promoted skill name to its SKILL.md" {
  local missing=""
  for bucket in engineering productivity misc; do
    for skill in $(skills_in_bucket "$bucket"); do
      # Expect a markdown link like [skill-name](...SKILL.md)
      if ! grep -qE "\[$skill\]\([^)]*SKILL\.md\)" "$TOP_README"; then
        missing="$missing $bucket/$skill"
      fi
    done
  done
  if [ -n "$missing" ]; then echo "Missing SKILL.md link in top README:$missing" >&2; return 1; fi
}

# --- Rule: promoted skills have an entry in plugin.json ---

@test "promoted skills have an entry in .claude-plugin/plugin.json" {
  local missing=""
  for bucket in engineering productivity misc; do
    for skill in $(skills_in_bucket "$bucket"); do
      if ! grep -q "$skill" "$PLUGIN_JSON"; then
        missing="$missing $bucket/$skill"
      fi
    done
  done
  if [ -n "$missing" ]; then echo "Not in plugin.json:$missing" >&2; return 1; fi
}

# --- Rule: non-promoted skills must NOT appear in top README ---

@test "non-promoted skills are NOT in top-level README.md" {
  local found=""
  for bucket in personal in-progress deprecated; do
    for skill in $(skills_in_bucket "$bucket"); do
      # Check for a markdown link pattern matching the skill name
      if grep -qE "\[$skill\]\(" "$TOP_README"; then
        found="$found $bucket/$skill"
      fi
    done
  done
  if [ -n "$found" ]; then echo "Non-promoted skill found in top README:$found" >&2; return 1; fi
}

# --- Rule: non-promoted skills must NOT appear in plugin.json ---

@test "non-promoted skills are NOT in .claude-plugin/plugin.json" {
  local found=""
  for bucket in personal in-progress deprecated; do
    for skill in $(skills_in_bucket "$bucket"); do
      if grep -q "$skill" "$PLUGIN_JSON"; then
        found="$found $bucket/$skill"
      fi
    done
  done
  if [ -n "$found" ]; then echo "Non-promoted skill in plugin.json:$found" >&2; return 1; fi
}

# --- Rule: each bucket folder has a README.md ---

@test "each bucket folder has a README.md" {
  local missing=""
  for bucket in engineering productivity misc personal in-progress deprecated; do
    local dir="$REPO/skills/$bucket"
    [ -d "$dir" ] || continue
    if [ ! -f "$dir/README.md" ]; then
      missing="$missing $bucket"
    fi
  done
  if [ -n "$missing" ]; then echo "Missing bucket README.md:$missing" >&2; return 1; fi
}

# --- Rule: bucket READMEs list every skill in the bucket with link to SKILL.md ---

@test "bucket READMEs list every skill with a SKILL.md link" {
  local missing=""
  for bucket in engineering productivity misc personal in-progress deprecated; do
    local readme="$REPO/skills/$bucket/README.md"
    [ -f "$readme" ] || continue
    for skill in $(skills_in_bucket "$bucket"); do
      if ! grep -qE "\[$skill\]\([^)]*SKILL\.md\)" "$readme"; then
        missing="$missing $bucket/$skill"
      fi
    done
  done
  if [ -n "$missing" ]; then echo "Missing from bucket README:$missing" >&2; return 1; fi
}

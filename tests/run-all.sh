#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Running all tests ==="
echo

bats "$DIR"/*.bats

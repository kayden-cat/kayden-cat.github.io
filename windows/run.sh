#!/usr/bin/env bash
# Dispatcher used by windows/run.cmd: run scripts/<name>.sh with the remaining arguments.
# Usage: windows/run.sh <name> [arguments]
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
name="${1:-}"
[[ -n "$name" ]] || { echo 'Usage: windows/run.sh <name> [arguments]' >&2; exit 2; }
shift
# Only plain script names; this blocks paths like ../something.
[[ "$name" =~ ^[a-z-]+$ && -f "$script_dir/../scripts/$name.sh" ]] || { echo "Unknown script: $name" >&2; exit 2; }
exec bash "$script_dir/../scripts/$name.sh" "$@"

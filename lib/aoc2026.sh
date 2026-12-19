# aoc2026.sh

[[ -n "${AOC_SOURCED:-}" ]] && { return 0 2>/dev/null || exit 0; } || AOC_SOURCED=1h

set -euo pipefail
LC_ALL=C

trap 'echo >&2 "Error - exited with status $? at line $LINENO"' ERR
shopt -s expand_aliases
declare -ga args=() results=()

_lib_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

for _file in "$_lib_dir"/*.sh; do
    [[ -f "$_file" ]] || continue
    . "$_file"
done

# Set -f (disable filename globbing) only after we have read the libraries
set -f

unset _lib_dir _file

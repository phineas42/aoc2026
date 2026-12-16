# Histogram.sh

[[ -n "${HISTOGRAM_SOURCED:-}" ]] && { return 0 2>/dev/null || exit 0; } || HISTOGRAM_SOURCED=1
. ${_lib_dir:-.}/Array.sh
set -euo pipefail
shopt -s expand_aliases

alias Histogram='declare -p "$1" &>/dev/null || declare -gA "$1"; local -n histogram="$1" #'

Histogram.New() {
  Histogram
}

Histogram.read_lines() {
  Histogram
  local value LC_ALL=C
  local -i count
  while IFS= read -r value; do
    count=${histogram["$value"]:-0}
    histogram["$value"]=$(( count + 1 )) ||:
  done
}

Histogram.from_array() {
  Histogram
  local -n array=$2
  local value
  local -i count
  while Array.iter ${!array}; do
    value=${results[0]}
    count=${histogram["$value"]:-0}
    histogram["$value"]=$(( count + 1 )) ||:
  done
}

Histogram.get() {
  Histogram
  local -r key=$2
  if [[ -v histogram["$key"] ]]; then
    declare -ga results=(${histogram["$key"]})
  else
    # Not found? that's just a zero-count
    declare -ga results=(0)
  fi
  return 0
}

Histogram.read_bytes() {
  Histogram
  local -a _array
  Array.read_bytes _array
  Histogram.from_array "${!histogram}" _array
}

Histogram.get_max() {
  Histogram
  local maxkey key
  local -i maxcount val found=0

  for key in "${!histogram[@]}"; do
    val=${histogram["$key"]}
    if (( ! found || maxcount < val)); then
      maxkey=$key
      maxcount=$val
      found=1
    fi
  done
  if (( found )); then
    declare -ga results=("$maxkey" $maxcount)
  else
    return -1
  fi
}

Histogram.get_min() {
  Histogram
  local minkey key
  local -i mincount val found=0

  for key in "${!histogram[@]}"; do
    val=${histogram["$key"]}
    if (( ! found || mincount > val)); then
      minkey=$key
      mincount=$val
      found=1
    fi
  done
  if (( found )); then
    declare -ga results=("$minkey" $mincount)
  else
    return -1
  fi
}

Histogram.del() {
  Histogram
  unset histogram[$2]
}

# Self-test code follows
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  Histogram.read_bytes _h <<<"abc123bcd"
  declare -p _h
  Histogram.get_min _h
  declare -p results
  Histogram.get_max _h
  declare -p results
fi

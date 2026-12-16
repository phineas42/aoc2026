# ByteHistogram.sh

[[ -n "${BYTEHISTOGRAM_SOURCED:-}" ]] && { return 0 2>/dev/null || exit 0; } || BYTEHISTOGRAM_SOURCED=1
. ${_lib_dir:-.}/Array.sh
set -euo pipefail
shopt -s expand_aliases

alias ByteHistogram='declare -p "$1" &>/dev/null || declare -ga "$1"; local -n bytehistogram="$1" #'

ByteHistogram.New() {
  ByteHistogram
}

ByteHistogram.from_array() {
  ByteHistogram
  local -n array=$2
  local value
  local -i count index
  for value in "${array[@]}"; do
    LC_CTYPE=C printf -v index '%d' "'$value"
    count=${bytehistogram[$index]:-0}
    bytehistogram[$index]=$(( count + 1 )) ||:
  done
}

ByteHistogram.read_bytes() {
  ByteHistogram
  local -a _array
  Array.read_bytes _array
  ByteHistogram.from_array "${!bytehistogram}" _array
}

ByteHistogram.get_max() {
  ByteHistogram
  local -i maxkey key maxcount val found=0

  for key in "${!bytehistogram[@]}"; do
    val=${bytehistogram[$key]}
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

ByteHistogram.get_min() {
  ByteHistogram
  local -i minkey key mincount val found=0

  for key in "${!bytehistogram[@]}"; do
    val=${bytehistogram[$key]}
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

# Self-test code follows
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  ByteHistogram.read_bytes _h <<<"abc123bcd"
  declare -p _h
  ByteHistogram.get_min _h
  declare -p results
  ByteHistogram.get_max _h
  declare -p results
fi

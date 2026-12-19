# Array.sh

[[ -n "${ARRAY_SOURCED:-}" ]] && { return 0 2>/dev/null || exit 0; } || ARRAY_SOURCED=1
. "${_lib_dir:-.}"/Cache.sh
shopt -s expand_aliases

alias Array='declare -p "$1" &>/dev/null || declare -ga "$1"; local -n array="$1"; [[ -v array[0] ]] || array[0]=0 #'

Array.New() {
  Array
}

Array.append() {
  Array
  array+=("$2")
  ((++array[0]))
  declare -ga results=(${array[0]})
}

Array.extend() {
  Array
  shift
  array+=("$@")
  (( array[0] += $# )) ||:
  declare -ga results=(${array[0]})
}

Array.get() {
  Array
  local -ri i=$2
  declare -ga results=(${array[i+1]})
}

Array.iter() {
  Array
  local -i i arraylen
  local cache_key=_${FUNCNAME[1]:-main}_iter_$1
  if Cache.get "$cache_key"; then
    (( i = results[0] + 1))
  else
    (( i = 1 ))
  fi
  (( arraylen = ${#array[@]} )) #TODO vet the len here
  if ((i < arraylen)); then
    declare -ga results=("${array[i]}")
    Cache.set "$cache_key" "$i"
    return 0
  else
    Cache.clear "$cache_key"
    return -1
  fi
}

Array.read_lines() {
  Array
  while IFS= read -r line; do
    array+=($line)
  done
  (( array[0] = ${#array[@]} - 1 )) ||:
}

Array.join() {
  Array
  local IFS=''
  declare -ga results=("${array[*]:1}")
}

# Create an Array from bytes on stdin. NUL and $'\1' are forbidden bytes.
Array.read_bytes() {
  Array
  local - IFS str splitstr
  IFS= read -rd '' str ||:
  str=${str%$'\n'} # strip up to one trailing newline from input
  splitstr=${str//?/&$'\1'}
  IFS=$'\1'
  Array.extend "${!array}" $splitstr # Note: $splitstr must not be quoted here
  declare -ga results=("${array[0]}")
}

Array.index() {
  Array
  local -r value=$2
  local -ir start=${3:-0}
  local -i i
  local -ir arraylen=${array[0]}
  declare -ga results
  for (( i=start ; i < arraylen ; ++i )); do
    if [[ "$value" == "${array[i+1]}" ]]; then
      results=("$i")
      return
    fi
  done
  results=(-1)
}

Array.contains() {
  Array
  local -r value=$2
  local -ir start=${3:-0}
  local -i i
  local -ir arraylen=${array[0]}
  for (( i=start ; i < arraylen ; ++i )); do
    if [[ "$value" == "${array[i+1]}" ]]; then
      return 0
    fi
  done
  return -1
}

Array.sum() {
  Array
  local -i acc=0
  local -ir arraylen=${array[0]}
  for (( i=1; i<= arraylen; ++i)); do
    ((acc+=${array[i]})) ||:
  done
  declare -ga results=($acc)
}

function Array.find_all() {
  Array
  local -r value=$2
  local -ir start=${3:-0}
  local -i i
  local -ir arraylen=${array[0]}
  declare -ga results=(0)
  for (( i=start ; i < arraylen ; ++i )); do
    if [[ "$value" == "${array[i]}" ]]; then
      (( results[${#results[@]}] = i )) ||:
    fi
  done
  (( results[0] = ${#results[@]} - 1 )) ||:
}
# Self-test code follows
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  Array.New my_array
  Array.extend my_array a b c
  declare -p my_array
  unset my_array
  my_input=$'a\nb\nc\n'
  # <<< appends an extra newline (just be aware)
  Array.read_bytes my_array <<<"$my_input"
  declare -p my_array
  while Array.iter my_array; do
    echo iter ${results[0]}
  done
fi

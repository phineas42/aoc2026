# utils.sh
#

set -euo pipefail
trap 'echo >&2 "Error - exited with status $? at line $LINENO"' ERR

# Read tokens from stdin and write frequency histogram
# Input:
#   - name of variable for saving histogram
#   - tokens on stdin
# Output:
#   None (histogram is written to named variable)
# Callers: 1.1, 1.2
function utils.histogram_readlines() {
  local varname=$1
  declare -p "$varname" &>/dev/null || declare -gA "$varname"
  local -n _histogram="$varname"
  _histogram=()
  local n
  while read n; do
    ((_histogram[$n]++)) ||:
  done
}

# Read tokens from stdin and write frequency histogram
# Input:
#   - name of variable for saving histogram
#   - string on stdin (each character is a token)
# Output:
#   None (histogram is written to named variable)
# Callers: 2.2
function utils.histogram_readstring() {
  local varname=$1
  declare -p "$varname" &>/dev/null || declare -gA "$varname"
  local -n _histogram="$varname"
  _histogram=()
  local n
  utils.array_readchars chars
  for n in ${chars[@]}; do
    ((_histogram[$n]++)) ||:
  done
}

# Find the max from a histogram
# Input: Histogram (associative array reference passed by name)
#        keys are strings
#        values are integers
# Output:
#   res1=key name for highest value in histogram. first one in the event of a tie
#   res2=key value for highest value in histogram.
# Callers: 1.1
function utils.histogram_getmax() {
  local -n _histogram=$1
  local maxkey
  local maxcount
  local key val

  for key in "${!_histogram[@]}"; do
    let val=${_histogram[$key]}
    if [[ ! -v maxkey ]] || ((maxcount < val)); then
      maxkey=$key   ||:
      let maxcount=$val
    fi
  done

  res1=$maxkey
  res2=$maxcount
}

# Find the min from a histogram
# Input: Histogram (associative array reference passed by name)
#        keys are strings
#        values are integers
# Output:
#   res1=key name for highest value in histogram. first one in the event of a tie
#   res2=key value for highest value in histogram.
# Callers: 1.2
function utils.histogram_getmin() {
  local -n _histogram=$1
  local minkey
  local mincount
  local key val

  for key in "${!_histogram[@]}"; do
    let val=${_histogram[$key]}
    if [[ ! -v minkey ]] || ((mincount > val)); then
      minkey=$key   ||:
      let mincount=$val
    fi
  done

  res1=$minkey
  res2=$mincount
}

# Read all characters into an array
# Input: Array (array reference passed by name)
#        character string on stdin
# Output:
#   none (Array is modified)
# Callers: 2.1, utils.histogram_readstring
function utils.array_readchars() {
  local varname=$1
  declare -p "$varname" &>/dev/null || declare -ga "$varname"
  local -n _chars="$varname"
  _chars=()
  local char
  while read -rn1 char; do
    _chars+=($char)
  done
}

# Find index of element in array starting at index
# Input:
#   array name
#   element to find
#   optional starting index
# Output:
#   res1= first index of element, or -1 if not found
# Callers: 2.1
function utils.array_indexof() {
  declare -n _array=$1
  declare e=$2
  local c arraylen i=${3:-0}
  let arraylen=${#_array[@]} ||:
  for ((;i<arraylen;i++)); do
    if [[ $e == ${_array[$i]} ]]; then
      let res1=$i ||:
      return
    fi
  done
  let res1=-1
  return
}

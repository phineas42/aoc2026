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
  local -a chars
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
  local maxkey maxcount key val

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
  local minkey mincount key val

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
  local arraylen i=${3:-0}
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

# Find index of character in string starting at index
# Input:
#   string
#   character to find
#   optional starting index
# Output:
#   res1= first index of char, or -1 if not found
# Callers:
#   3.1
function utils.string_indexof() {
  declare string=$1
  declare e=$2
  local strlen i=${3:-0}
  let strlen=${#string} ||:
  for ((;i<strlen;i++)); do
    if [[ $e == ${string:$i:1} ]]; then
      let res1=$i ||:
      return
    fi
  done
  let res1=-1
  return
}



# Read all lines, characters into a grid
# Input: Grid (array reference passed by name)
#        lines of character string on stdin
# Output:
#   none (Grid is modified)
function utils.grid_readlines() {
  local varname=$1
  declare -p "$varname" &>/dev/null || declare -ga "$varname"
  local -n _grid="$varname"
  _grid=()
  readarray _grid
}

# Get character from grid at coordinates
# Input:
#   grid name reference
#   x coordinate (column)
#   y coordinate (row)
# Output:
#   res1=character
# Callers:
#   utils.grid_indexof, 3.1
function utils.grid_get() {
  local -n _grid_get_grid=$1
  local x=$2
  local y=$3
  local row=${_grid_get_grid[$y]}
  local cell=${row:$x:1}
  res1=$cell
}

# Search the grid for a character along a diagonal line
# Input
#   grid name reference
#   character to find
#   starting x coordinate
#   starting y coordinate
# Output:
#   res1=found x coordinate, or -1 if not found
#   res2=found y coordinate
#   res3=linear offset of found location from start location
function utils.grid_indexof() {
  local -n _grid=$1
  local e=$2
  local start_x=${3:-0}
  local start_y=${4:-0}
  local y x c
  for ((y=start_y,x=start_x; y<${#_grid[@]} && x<${#_grid}; y++, x++)); do
    utils.grid_get _grid $x $y
    if [[ $res1 == $e ]]; then
      res1=$x
      res2=$y
      res3=$((x-start_x))
      return
    fi
  done
  res1=-1
  return
}

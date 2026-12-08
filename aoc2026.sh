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


# Grid:
# =(width height @data)

# Read all lines, characters into a grid
# Input: Grid (array reference passed by name)
#        lines of character string on stdin
# Output:
#   none (Grid is modified)
# NOTE:
#   Assumes single '\n' between lines, and ' ' is not in the input
function utils.grid_readlines() {
  local varname=$1
  declare -p "$varname" &>/dev/null || declare -ga "$varname"
  local -n _grid="$varname"
  local -a _gridlines=()
  readarray _gridlines
  local width=$((${#_gridlines[0]} - 1)) #assume a trailing newline will be stripped
  local height=${#_gridlines[@]}
  local rowdata
  _grid=($width $height)
  for row in ${_gridlines[@]}; do
    printf -v rowdata "%s" "${row//?/& }"
    _grid+=($rowdata)
  done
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
  local width=${_grid_get_grid[0]}
  local height=${_grid_get_grid[1]}
  declare -g res1
  res1=${_grid_get_grid[2 + $y * $width + $x]}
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
  local width=${_grid[0]} height=${_grid[1]}
  for ((y=start_y,x=start_x; y<height && x<width; y++, x++)); do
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

# find a character in a [sub-]grid
# return coord or -1
function utils.grid_find() {
  local -n _grid=$1
  local e=$2
  # subgrid_x_offset sets an upper-left bound (inclusive)
  local -i subgrid_x_offset=${3:- 0}
  local -i subgrid_y_offset=${4:- 0}
  # Given a coordinate for start_after, generate the next match after that one
  local -i start_after_x=${5:- -1}
  local -i start_after_y=${6:- -1}
  local width=${_grid[0]}
  local height=${_grid[1]}
  local -i lx ly
  if ((start_after_y >= 0)); then
    ly=$start_after_y
    start_after_y=0
  else
    ly=$subgrid_y_offset
  fi
  for ((; ly<height; ly++)); do
    if ((start_after_x >= 0)); then
      lx=$((start_after_x+1))
      start_after_x=0 # only start_after_x one time
    else
      lx=$subgrid_x_offset
    fi
    for ((; lx<width; lx++)); do
      utils.grid_get _grid lx ly
      if [[ $res1 == $e ]]; then
        res1=$lx
        res2=$ly
        return
      fi
    done
  done
  res1=-1
  return
}

function utils.cache_set() {
  local _cache_key=_cache_$1
  declare -p "$_cache_key" &>/dev/null || declare -ga "$_cache_key"
  local -n _cache_line="$_cache_key"
  shift
  _cache_line=("${@:1}")
}

function utils.cache_get() {
  local _cache_key=_cache_$1
  if declare -p "$_cache_key" &>/dev/null; then
    local -n _cache_line="$_cache_key"
    declare -ga cache=("${_cache_line[@]}")
    return 0
  else
    return 1
  fi
}

function utils.cache_clear() {
  local _cache_key=_cache_$1
  if declare -p "$_cache_key" &>/dev/null; then
    unset -v "$_cache_key"
    return
  else
    return 1
  fi
}

# invocation: while utils.grid_findnext "inner_grid" grid \# $corner_x $corner_y; do
# find a character in a [sub-]grid
# return coord or -1
function utils.grid_findnext() {
  local generator_name=$1
  local -n _grid=$2
  local e=$3
  # subgrid_x_offset sets an upper-left bound (inclusive)
  local -i subgrid_x_offset=${4:- 0} subgrid_y_offset=${5:- 0}
  local -i lx ly resume_x resume_y
  local cache_key=grid_findnext_${generator_name}
  if utils.cache_get ${cache_key}; then
    let resume_x=cache[0]+1 resume_y=cache[1] ||:
  else
    let resume_x=-1 resume_y=-1 ||:
    echo utils.grid_findnext $generator_name 
  fi
  local width=${_grid[0]} height=${_grid[1]}
  for ((ly = resume_y >= 0 ? resume_y : subgrid_y_offset; ly<height; ly++)); do
    let resume_y=0 ||:
    for ((lx = resume_x >= 0 ? resume_x : subgrid_x_offset; lx<width; lx++)); do
      let resume_x=0 ||:
      utils.grid_get _grid lx ly
      if [[ $res1 == $e ]]; then
        res1=$lx
        res2=$ly
        utils.cache_set ${cache_key} $lx $ly
        return 0
      fi
    done
  done
  utils.cache_clear ${cache_key}
  return -1
}

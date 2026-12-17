# IndexGrid.sh
#

[[ -n "${INDEXGRID_SOURCED:-}" ]] && { return 0 2>/dev/null || exit 0; } || INDEXGRID_SOURCED=1
. ${_lib_dir:-.}/String.sh
. ${_lib_dir:-.}/Cache.sh
shopt -s expand_aliases

alias IndexGrid='declare -p "$1" &>/dev/null || declare -ga "$1"; local -n indexgrid="$1" #'

# IndexGrid:
# =(width height count [ x y ] ... )

IndexGrid.read_lines() {
  IndexGrid
  local - IFS LC_ALL value _line
  local -i line_number
  value=$2
  LC_ALL=C
  line_number=0
  indexgrid=(0 0 0)
  while IFS= read -r _line; do
    indexgrid[0]=${#_line}
    String.find_all _line $value
    for result in ${results[@]:1}; do
      indexgrid+=("$result" "$line_number")
    done
    ((line_number++)) ||:
  done
  indexgrid[1]=$line_number
  indexgrid[2]=$(((${#indexgrid[@]}-3)/2))
}

IndexGrid.iter() {
  IndexGrid
  local cache_key
  local -i start_x start_y i j y max_i max_j
  if (($# > 2)); then
    start_x=$2
    start_y=$3
    cache_key=_${FUNCNAME[1]:-main}_iter_$1_${start_x}_${start_y}
  else
    start_x=0
    start_y=0
    cache_key=_${FUNCNAME[1]:-main}_iter_$1
  fi
  if Cache.get $cache_key; then
    i=$((results[0] + 1))
  else
    i=0
  fi
  ((max_i=indexgrid[2])) ||:
  ((j=3+2*i+1, max_j=${#indexgrid[@]})) ||:
  # Fast forward to start_x and start_y
  while ((i<max_i && j<max_j && (y = indexgrid[j], 1) && y <= start_y && (y < start_y || ((x = indexgrid[j-1], 1) && x < start_x)))); do
    ((i++, j+=2))
  done
  if ((i < max_i)); then
    declare -ga results=("${indexgrid[j-1]}" "${indexgrid[j]}")
    Cache.set $cache_key $i
    return 0
  else
    Cache.clear $cache_key
    return -1
  fi
}
alias ,,IndexGrid.find=';
  declare -n _ref_grid="${args[0]}" _ref_start="${args[1]}"
  declare -ga results=()
  ((_width=_ref_grid[0], _height=_ref_grid[1], _max_i=_ref_grid[2]))
  declare -i _i _max_i _j _x _y _min_x=${args[2]:-0} _min_y=${args[3]:-0} _max_x=${args[4]:-$_width} _max_y=${args[5]:-$_height}
  for ((_i=_ref_start, _max_i=_ref_grid[2]; _i < _max_i; ++_i)); do
    ((_j=3+2*_i, _x=_ref_grid[_j], _y=_ref_grid[_j+1])) ||:
    if ((_x >= _max_x)); then
      continue
    fi
    if ((_y >= _max_y)); then
      break
    fi
    if ((_x >= _min_x && _y >= _min_y)); then
      ((_ref_start=_i+1))
      results=($_x $_y)
      break
    fi
  done
  ((${#results[@]})) '

IndexGrid.is_set() {
  IndexGrid
  IndexGrid.all_set ${!indexgrid} $1 $2
}

IndexGrid.all_set() {
  IndexGrid
  local -i i j numargs test_x test_y
  for ((numargs=$#, i=3; i<=numargs; i+=2)); do
    ((test_x=${@:i-1:1}, test_y=${@:i:1})) ||:
    for ((lengrid=${#indexgrid[@]}, j=4; j<lengrid; j+=2)); do
      ((x=indexgrid[j-1], y=indexgrid[j])) ||:
      if ((x==test_x && y==test_y)); then
        continue 2 # Value was found, go to next all_set argument
      fi
      if ((y>test_y)); then
        return -1
      fi
    done
    return -1
  done
  return 0
}

# Self-test code follows
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  IndexGrid.read_lines _mygrid X <<<$'...\n.X.\n.X.'
  declare -p _mygrid
  while IndexGrid.iter _mygrid; do
    echo ${results[0]},${results[1]}
  done
fi

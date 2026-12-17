# ByteGrid.sh
#

[[ -n "${BYTEGRID_SOURCED:-}" ]] && { return 0 2>/dev/null || exit 0; } || BYTEGRID_SOURCED=1
LC_ALL=C
shopt -s expand_aliases
alias ByteGrid='declare -p "$1" &>/dev/null || declare -ga "$1"; local -n bytegrid="$1" #'

ByteGrid.read_lines() {
  ByteGrid
  local - line
  bytegrid=(0 0 "")
  IFS= read -r line
  bytegrid[2]=${line//$'\n'}
  bytegrid[0]=${#line}
  IFS= read -rd '' line ||:
  bytegrid[2]+=${line//$'\n'}
  bytegrid[1]=$((${#bytegrid[2]}/${bytegrid[0]}))
}

ByteGrid.get_byte() {
  ByteGrid
  local -i x y i width
  ((x=$2, y=$3, width=bytegrid[0], i=y*width+x)) ||:
  declare -ga results=(${bytegrid[2]:i:1})
}
alias ,,ByteGrid.get_byte=';
  declare -n _ref_grid="${args[0]}"
  results=( ${_ref_grid[2]:args[2]*_ref_grid[0]+args[1]:1} )
'

ByteGrid.get_bytes() {
  ByteGrid
  local -i x y i j width numpairs
  ((numpairs=($# - 1)/2, width=bytegrid[0])) ||:
  declare -ga results=()
  for ((j=0; j<numpairs; j++)); do
    ((x=${@:2*j+1:1}, y=${@:2*j+2:1}, i=y*width+x)) ||:
    results[j]=${bytegrid[2]:i:1}
  done
}

ByteGrid.find_all() {
  ByteGrid
  local -i i width n x y
  local c value
  value=$2
  ((width=bytegrid[0]))
  declare -ga results=()
  n=0
  while ((i<width)); do
    c=${bytegrid[2]:i:1}
    if [[ c == $value ]]; then
      ((y=i/width, x=i-y*width, results[n]=x, results[n+1]=y)) ||:
      ((n+=2))
      ((++i))
    fi
  done
}
alias ,,ByteGrid.find=';
  declare _c=${args[1]}
  declare -n _ref_grid="${args[0]}" _ref_start="${args[2]}"
  declare -i _i _width _height _max_i
  declare -i _x _y _min_x=${args[3]:-0} _min_y=${args[4]:-0}
  for ((_i=_ref_start, _width=_ref_grid[0], _height=_ref_grid[1], _max_i=${#_ref_grid[2]}; _i < _max_i; ++_i)); do
    _char=${_ref_grid[2]:_i:1}
    if [[ "$_c" == "$_char" ]]; then
      ((_y=_i/_width, _x=_i-_y*_width)) ||:
      if ((_x >= _min_x && _y >= _min_y)); then
        ((_ref_start=_i+1))
        results=($_x $_y)
        break
      fi
    fi
  done
  ((_max_i - _i)) '

#    if args=(_bytegrid \# $x3 $y3 $x4 $y4) ,,ByteGrid.all_set; then}
alias ,,ByteGrid.all_set=';
  declare -n _ref_grid="${args[0]}"
  declare _c=${args[1]}
  declare -i ret=1
  for ((_width=_ref_grid[0], _i=2; _i<${#args[@]}; _i+=2)); do
    ((_x=args[_i], _y=args[_i+1], _j=_y*_width+_x))
    if ((_x < 0 || _y < 0 )); then
      ret=0
      break
    fi
    _char=${_ref_grid[2]:_j:1}
    if [[ "$_c" != "$_char" ]]; then
      ret=0
      break
    fi
  done
  ((ret)) '

# Self-test code follows
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  ByteGrid.read_lines _mygrid X <<<$'...\n.X.\n.X.'
  declare -p _mygrid
fi

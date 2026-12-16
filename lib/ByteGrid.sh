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

# Self-test code follows
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  ByteGrid.read_lines _mygrid X <<<$'...\n.X.\n.X.'
  declare -p _mygrid
fi

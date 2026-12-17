# String.sh
#

[[ -n "${STRING_SOURCED:-}" ]] && { return 0 2>/dev/null || exit 0; } || STRING_SOURCED=1

shopt -s expand_aliases

alias String='declare -p "$1" &>/dev/null || declare -ga "$1"; local -n string="$1"; [[ -v string[0] ]] || string[0]=0 #'

String.index() {
  String
  declare -r value=$2
  local -ir start=${3:-0}
  local -i i
  local -ir strlen=${#string}
  declare -ga results
  for (( i=start ; i < strlen ; ++i )); do
    if [[ $value == ${string:$i:1} ]]; then
      results=($i)
      return
    fi
  done
  results=(-1)
}

String.find_all() {
  String
  local -r value=$2
  local -ir start=${3:-0}
  local -i i
  local -ir strlen=${#string}
  declare -ga results=(0)
  for (( i=start ; i < strlen ; ++i )); do
    if [[ "$value" == "${string:$i:1}" ]]; then
      results+=($i)
    fi
  done
  let results[0]=${#results[@]}-1 ||:
}

# Self-test code follows
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  foo="Here"
  String.find_all foo e
  declare -p results
fi

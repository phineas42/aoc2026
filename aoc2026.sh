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
function utils.histogram_read() {
  local -n _histogram=$1
  _histogram=()
  local n
  while read n; do
    ((_histogram[n]++)) ||:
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

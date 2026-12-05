# utils.sh
#

set -euo pipefail

# Find the max from a histogram
# Input: Histogram (associative array reference passed by name)
#        keys are strings
#        values are integers
# Output:
#   res1=key name for highest value in histogram. first one in the event of a tie
#   res2=key value for highest value in histogram.
function utils.histogram_getmax() {
  local -n histogram=$1
  local maxkey
  local maxcount
  local key val

  for key in "${!histogram[@]}"; do
    let val=${histogram[$key]}
    if [[ ! -v maxkey ]] || ((maxkey < key)); then
      maxkey=$key   ||:
      let maxcount=$val
    fi
  done

  res1=$maxkey
  res2=$maxcount
}

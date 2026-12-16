# Cache.sh

[[ -n "${CACHE_SOURCED:-}" ]] && { return 0 2>/dev/null || exit 0; } || CACHE_SOURCED=1

shopt -s expand_aliases

alias Cache='declare -p "_cache_${1//./_}" &>/dev/null || declare -ga "_cache_${1//./_}"; local -n cache="_cache_${1//./_}" #'

Cache.set() {
  Cache
  shift
  cache=("$@")
}

Cache.get() {
  Cache
  if [[ -v cache ]]; then
    declare -ga results=("${cache[@]}")
    return 0
  else
    return 1
  fi
}

Cache.clear() {
  Cache
  if [[ -v cache ]]; then
    unset -v cache
    return 0
  else
    return 1
  fi
}

# Self-test code follows
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  Cache.get foo || echo success
  val=1
  Cache.set foo $val
  unset val
  Cache.get foo && echo success
  val=${results[0]}
  declare -p val
  unset val
  Cache.clear foo
  Cache.get foo
  val=${results[0]}
  declare -p val
fi

# Load after compinit. Generators must register their handler via compdef
# (directly or through bashcompinit).
typeset -gA _lazy_completion_keys _lazy_completion_handlers

_lazy_completion_load() {
  # Picocli defines a compopt alias while loading its Bash compatibility code.
  setopt localoptions aliases
  local tool=$1 exe=$2 fingerprint=$3
  shift 3
  local dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions"
  local file="$dir/$tool.zsh" header tmp handler
  [[ -r $file ]] && IFS= read -r header < "$file"
  if [[ $header != "# $fingerprint" ]]; then
    mkdir -p -m 700 -- "$dir" || return 1
    tmp=$(mktemp "$dir/.$tool.XXXXXXXX") || return 1
    {
      print -r -- "# $fingerprint" > "$tmp" || return 1
      "$exe" "$@" >> "$tmp" 2>/dev/null || return 1
      grep -q "^[^#[:space:]]" "$tmp" || return 1
      zsh -fn "$tmp" || return 1
      mv -f -- "$tmp" "$file" || return 1
    } always {
      [[ ! -e $tmp ]] || rm -f -- "$tmp"
    }
  fi

  # Capture the generated handler, keeping our version check on every Tab.
  local wrapper=${_comps[$tool]}
  {
    source "$file" || return 1
    handler=${_comps[$tool]}
    [[ -n $handler && $handler != "$wrapper" ]] || return 1
    _lazy_completion_handlers[$tool]=$handler
    _lazy_completion_keys[$tool]=$fingerprint
  } always {
    _comps[$tool]=$wrapper
  }
}

_lazy_completion_dispatch() {
  local tool=$1 exe=${commands[$1]}
  [[ -x $exe ]] || return 1
  exe=${exe:A}
  zmodload -F zsh/stat b:zstat || return 1
  local -A info
  zstat -H info "$exe" || return 1
  local fingerprint="${(qqqq)exe}:$info[mtime]:$info[inode]:$info[size]"
  if [[ ${_lazy_completion_keys[$tool]} != "$fingerprint" ]]; then
    _lazy_completion_load "$tool" "$exe" "$fingerprint" "${@:2}" || return 1
  fi
  # As in Zsh's _dispatch, a compdef handler can include arguments.
  eval "${_lazy_completion_handlers[$tool]}"
}

# Usage: lazy_completion <command> <generator arguments...>
# Example: lazy_completion quarkus completion
#   On the first Tab after "quarkus ", run "quarkus completion" if the
#   cache is missing or stale. Later Tabs reuse the loaded handler until
#   the executable's resolved path, mtime, inode or size changes.
#   Commands missing from PATH at registration time are skipped.
lazy_completion() {
  (( $+functions[compdef] && $+commands[$1] )) || return 0
  compdef "_lazy_completion_dispatch ${(j: :)${(q)@}}" "$1"
}

# Register shared tools here. For machine-specific tools use ~/.zshrc.local.
lazy_completion quarkus completion

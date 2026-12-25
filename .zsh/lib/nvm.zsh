# Optional NVM integration. Never install NVM or download Node versions.
() {
  local root=${NVM_DIR:-$HOME/.nvm}
  local base=${${(%):-%x}:A:h:h}
  local wrappers=$base/nvm-bin
  local -a scripts nodes
  local tool node
  scripts=("$root/nvm.sh")
  if [[ $OSTYPE == darwin* && $root == "$HOME/.nvm" ]]; then
    scripts+=(/opt/homebrew/opt/nvm/nvm.sh /usr/local/opt/nvm/nvm.sh)
  fi

  # A child shell may have inherited the wrapper directory.
  for tool in node npm npx; do
    path=("${(@)path:#$wrappers/$tool-bin}")
  done
  local script
  for script in "${scripts[@]}"; do
    [[ -f $script && -r $script && -s $script ]] || continue
    export NVM_DIR=$root
    typeset -g _nvm_init_script=$script
    if (( ! $+functions[nvm] )); then
      nvm() {
        unfunction nvm
        source "$_nvm_init_script" --no-use || return 1
        nvm "$@"
      }
    fi

    nodes=("$root"/versions/node/v<->.<->.<->/bin/node(N-*))
    (( $#nodes )) || return 0
    for tool in node npm npx; do
      [[ -x $wrappers/$tool-bin/$tool ]] || continue
      for node in "${nodes[@]}"; do
        [[ -x ${node:h}/$tool ]] || continue
        path=("$wrappers/$tool-bin" "$path[@]")
        break
      done
    done
    if (( $+functions[compdef] )) && [[ ${commands[npm]} == "$wrappers/npm-bin/npm" ]]; then
      source "$base/nvm-resolve.zsh"
      compdef _nvm_npm_completion npm
    fi
    return 0
  done
  return 0
}

# npm ships its own completion script. Load it directly, then reuse the
# handler until the project selects another npm or the script changes.
_nvm_npm_completion() {
  local REPLY npm_bin=${commands[npm]}
  if [[ ${npm_bin:A:t} == nvm-exec ]]; then
    _nvm_resolve_bin npm || return 1
    npm_bin=$REPLY/npm
  fi
  local script=${npm_bin:A:h:h}/lib/utils/completion.sh
  [[ -r $script ]] || { _npm "$@"; return; }
  local -x NPM_CONFIG_UPDATE_NOTIFIER=false
  local -a mtime
  zmodload -F zsh/stat b:zstat || return 1
  zstat -A mtime +mtime "$script" || return 1
  if [[ $_nvm_npm_key != "$script:$mtime" ]]; then
    {
      source "$script" || return 1
      typeset -g _nvm_npm_handler=${_comps[npm]}
      [[ $_nvm_npm_handler != _nvm_npm_completion ]] || return 1
      typeset -g _nvm_npm_key="$script:$mtime"
    } always {
      compdef _nvm_npm_completion npm
    }
  fi
  eval "$_nvm_npm_handler"
}

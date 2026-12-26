# ===== Expansion and Globbing
setopt extended_glob # treat #, ~, and ^ as part of patterns for filename generation

# ==== Completion rules
setopt complete_in_word # stays where it is and completion is done from both ends
setopt always_to_end # When completing from the middle of a word, move the cursor to the end of the word

zstyle ':completion:*' use-cache on # for slow completions
zstyle ':completion:*' menu select=5 # complete menu on 5 or more entries
# 0 -- vanilla completion (abc => abc)
# 1 -- smart case completion (abc => Abc)
# 2 -- word flex completion (abc => A-big-Car)
# 3 -- full flex completion (abc => ABraCadabra)
zstyle ':completion:*' matcher-list '' \
 'm:{a-z\-}={A-Z\_}' \
 'r:[^[:alpha:]]||[[:alpha:]]=** r:|=* m:{a-z\-}={A-Z\_}' \
 'r:[[:ascii:]]||[[:ascii:]]=** r:|=* m:{a-z\-}={A-Z\_}'

# Let Zsh's _ssh_hosts and _hosts read SSH config and known_hosts on demand.
zstyle ':completion:*:hosts' use-ip yes

# Autosuggestions are optional on machines without the submodule.
if [[ -r ${${(%):-%x}:A:h}/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source "${${(%):-%x}:A:h}/zsh-autosuggestions/zsh-autosuggestions.zsh"
  # Bind widgets once at the first prompt, after key_bindings.zsh has loaded.
  typeset -g ZSH_AUTOSUGGEST_MANUAL_REBIND=1
  # Our successful-command strategy searches a small in-memory list.
  unset ZSH_AUTOSUGGEST_USE_ASYNC
fi

# Prefer local overrides and keep each completion directory only once.
typeset -U fpath
fpath=(
  ~/.zsh-completions(N-/)
  /opt/homebrew/share/zsh/site-functions(N-/)
  /opt/homebrew/opt/zsh-completions/share/zsh-completions(N-/)
  /usr/local/share/zsh/site-functions(N-/)
  /usr/local/share/zsh-completions(N-/)
  /usr/share/zsh/vendor-completions(N-/)
  "${fpath[@]}"
)

# Keep the completion index separate from individual command caches.
autoload -Uz compinit
() {
  local cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
  if [[ ! -d $cache ]]; then
    mkdir -p -m 700 -- "$cache" 2>/dev/null
  fi
  if [[ ! -d $cache || ! -w $cache ]]; then
    compinit -i -D
    return
  fi
  zstyle ':completion:*' cache-path "$cache/compcache"
  local dump="$cache/zcompdump-$HOST-$ZSH_VERSION"
  # Check permissions and the completion index once a day. compinit
  # leaves a valid dump untouched, so record a successful check ourselves.
  local -a recent
  recent=("$dump"(N.mh-24))
  if (( $#recent )) && [[ -s $dump ]]; then
    compinit -C -d "$dump"
  else
    compinit -i -d "$dump" && [[ -s $dump ]] && touch "$dump"
  fi
}

# hostmux 1.4.1 expects a global $hosts list. Resolve SSH targets on demand.
if (( $+commands[hostmux] )); then
  _hostmux_with_ssh() {
    local state state_descr line
    local -A opt_args
    local -i ret=1
    local -a definitions
    definitions=("${^fpath[@]}"/_hostmux(N-.))
    if (( $#definitions )); then
      autoload -Uz _hostmux
      _hostmux
    else
      # Keep destination completion when the package ships only the CLI.
      # Do not suggest hosts for layouts, files or other option arguments.
      [[ $PREFIX == -* || ${words[CURRENT-1]} == -[lfsco] ]] && return 1
      state=destinations
    fi
    if [[ $state == destinations ]]; then
      compset -P '*@'
      _ssh_hosts && ret=0
    fi
    return ret
  }
  compdef _hostmux_with_ssh hostmux
fi

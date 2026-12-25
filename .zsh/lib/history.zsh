# ==== Command history
HISTFILE=$HOME/.zsh_history
HISTSIZE=100000
SAVEHIST=$HISTSIZE

# SHARE_HISTORY appends timestamped commands and imports other shells' entries.
unsetopt inc_append_history inc_append_history_time
setopt share_history extended_history

setopt hist_ignore_all_dups # Keep the most recent occurrence of each command.
setopt hist_reduce_blanks   # Remove redundant whitespace.
setopt hist_ignore_space    # Skip commands starting with a space.
setopt hist_verify          # Show expansions such as !! for review before running.

autoload -Uz add-zsh-hook

# Reject only simple invocations of unknown commands. This hook controls
# history, never execution. Keep paths, expansions and compound commands.
_history_known_command() {
  local line=${1%$'\n'} cmd dir
  [[ $line != *[\;\|\&\<\>\(\)\`$'\n']* ]] || return 0
  cmd=${line%%[[:space:]]*}
  [[ $cmd == [a-zA-Z0-9_]* && $cmd != *[^a-zA-Z0-9_.+-]* ]] || return 0
  whence -w -- "$cmd" >/dev/null && return 0
  [[ $cmd == *.* && -n ${saliases[${cmd:e}]-} ]] && return 0
  if [[ -o auto_cd ]]; then
    for dir in . "${cdpath[@]}"; do
      [[ -d $dir/$cmd ]] && return 0
    done
  fi
  return 1
}

# Opt in only tools with a predictable subcommand or module position.
# A hostname, filename or search term can also differ by just one letter.
typeset -ga HISTORY_SUBCOMMAND_TOOLS
HISTORY_SUBCOMMAND_TOOLS=(
  # Version control and code hosting
  gh git glab

  # Package management
  apt apt-cache apt-get brew dpkg pkg snap

  # Java and JVM build tools
  gradle gradlew ./gradlew mvn mvnw ./mvnw quarkus sdk

  # JavaScript and Node.js
  ng npm nvm pnpm yarn

  # Ruby, Python, Rust and Elixir
  bundle bundler cargo gem mix pip uv

  # Static sites and Xcode projects
  hugo xcodegen

  # Containers and orchestration
  container docker helm kubectl oc podman

  # Virtual machines and infrastructure provisioning
  multipass terraform tofu vagrant

  # Configuration management
  ansible ansible-config ansible-galaxy ansible-vault

  # Networking and VPN
  globalprotect ip networksetup nmcli

  # Services, monitoring and system logs
  journalctl log monit service systemctl

  # Storage and ZFS
  diskutil gpart zfs zpool zsysctl

  # FreeBSD updates, boot environments and jails
  bectl etcupdate ezjail-admin freebsd-update jexec

  # Ubuntu Pro and firmware updates
  fwupdmgr pro

  # GNOME and D-Bus
  dconf gdbus gnome-extensions gsettings

  # macOS preferences and backups
  defaults tmutil

  # Cryptography and credential management
  gpg keepassxc-cli openssl security

  # Terminal multiplexing
  tmux
)

typeset -ga HISTORY_COMMAND_WRAPPERS
HISTORY_COMMAND_WRAPPERS=(sudo doas)

# Exactly one insertion, deletion, substitution or adjacent transposition.
_history_one_edit() {
  local a=$1 b=$2 i=1
  (( ${#a} >= ${3:-3} && ${#b} >= ${3:-3} && ${#a} <= 64 && ${#b} <= 64 )) || return 1
  [[ $a != "$b" ]] || return 1
  while [[ $a[i] == "$b[i]" ]]; do (( ++i )); done
  [[ ${a[i+1,-1]} == "${b[i,-1]}" ||
     ${a[i,-1]} == "${b[i+1,-1]}" ||
     ${a[i+1,-1]} == "${b[i+1,-1]}" ||
     ( $a[i] == "$b[i+1]" && $a[i+1] == "$b[i]" &&
       ${a[i+2,-1]} == "${b[i+2,-1]}" ) ]]
}

_history_flush_failure() {
  if [[ -n ${_history_failed-} ]]; then
    print -sr -- "$_history_failed"
    unset _history_failed
  fi
  return 0
}

# Compare the first differing word only. Require identical arguments after
# it and never evaluate command text or look up a jail's PATH on the host.
_history_correction() {
  local prev=$1 next=$2 tool word old MATCH MBEGIN MEND
  local -a match mbegin mend
  local wrapped=0
  local jail='^jexec +([a-zA-Z0-9_.-]+) +(.+)$'
  local service='^service +([a-zA-Z0-9_.-]+) +(.+)$'
  local module='^ansible +[^ -][^ ]* +(-m|--module-name) +'
  local pattern='^[a-zA-Z][a-zA-Z-]+$'

  tool=${next%% *}
  if (( ${HISTORY_COMMAND_WRAPPERS[(Ie)$tool]} )); then
    [[ $prev == "$tool "* ]] || return 1
    prev=${prev#* }
    next=${next#* }
    wrapped=1
  fi
  # Only descend when the jail is unchanged. Allow jexxec -> jexec too.
  if [[ $next =~ $jail && $prev == "jexec $match[1] "* ]]; then
    prev=${prev#jexec $match[1] }
    next=$match[2]
    wrapped=1
  fi

  tool=${next%% *}
  if (( wrapped )) && [[ ${prev%% *} != "$tool" ]]; then
    old=${prev%% *}
    [[ $old == [a-zA-Z]* && $old != *[^a-zA-Z0-9_-]* &&
       ${prev#"$old"} == "${next#"$tool"}" ]] || return 1
    # Never discard a failed wrapper invocation merely because the inner
    # program isn't installed in this shell. Require a successful retry.
    (( ${HISTORY_SUBCOMMAND_TOOLS[(Ie)$tool]} )) || [[ $tool == jexec ]] || return 1
    _history_one_edit "$old" "$tool" 2
    return
  fi

  (( ${HISTORY_SUBCOMMAND_TOOLS[(Ie)$tool]} )) || return 1
  local prefix="$tool "
  case $tool in
    jexec) return 1 ;;
    service)
      [[ $next =~ $service ]] || return 1
      prefix="service $match[1] " ;;
    ansible)
      [[ $next =~ $module ]] || return 1
      prefix=$MATCH
      pattern='^[a-zA-Z][a-zA-Z0-9_.-]*$' ;;
    mvn|mvnw|./mvnw|gradle|gradlew|./gradlew) pattern='^[a-zA-Z:][a-zA-Z0-9_:-]*$' ;;
    systemctl)
      case $next in
        'systemctl --user '*) prefix='systemctl --user ' ;;
        'systemctl --system '*) prefix='systemctl --system ' ;;
      esac ;;
    gpg|journalctl|dpkg) prefix="$tool --" ;;
    networksetup) prefix='networksetup -'; pattern='^[a-zA-Z][a-zA-Z0-9-]*$' ;;
    openssl|mix) pattern='^[a-zA-Z][a-zA-Z0-9_.-]*$' ;;
  esac
  [[ $prev == "$prefix"* && $next == "$prefix"* ]] || return 1
  prev=${prev#"$prefix"}
  next=${next#"$prefix"}
  old=${prev%% *}
  word=${next%% *}
  [[ $old =~ $pattern && $word =~ $pattern &&
     ${prev#"$old"} == "${next#"$word"}" ]] || return 1
  _history_one_edit "$old" "$word"
}

# Avoid delaying unrelated commands such as sudo vim or sudo -u user.
# An unknown inner executable may be a typo, or only exist in root's PATH.
_history_candidate() {
  local line=$1 tool=${1%% *} inner
  [[ $line == *' '* && $line != *[\;\|\&\<\>\(\)\`$'\n']* ]] || return 1
  if (( ${HISTORY_COMMAND_WRAPPERS[(Ie)$tool]} )); then
    inner=${line#* }
    inner=${inner%% *}
    [[ $inner == [a-zA-Z]* && $inner != *[^a-zA-Z0-9_-]* ]] || return 1
    if (( ! ${HISTORY_SUBCOMMAND_TOOLS[(Ie)$inner]} )); then
      whence -w -- "$inner" >/dev/null && return 1
    fi
  elif (( ! ${HISTORY_SUBCOMMAND_TOOLS[(Ie)$tool]} )); then
    return 1
  fi
  whence -w -- "$tool" >/dev/null
}

_history_filter() {
  local line=${1%$'\n'}
  if _history_candidate "$line"; then
    if [[ -n ${_history_failed-} ]]; then
      [[ $PWD == "$_history_dir" ]] && _history_correction "$_history_failed" "$line" ||
        _history_flush_failure
    fi
    typeset -g _history_held=$line _history_dir=$PWD
    # Leave it editable with Up, but defer adding it to shared history.
    return 1
  fi
  _history_flush_failure
  _history_known_command "$1"
}

_history_result() {
  local rc=$?
  [[ -n ${_history_held-} ]] || return 0
  if (( rc == 0 )); then
    unset _history_failed
    print -sr -- "$_history_held"
  else
    _history_flush_failure
    typeset -g _history_failed=$_history_held
  fi
  unset _history_held
  return 0
}

_history_save_exit() {
  # Ctrl-D has no next zshaddhistory event to flush the pending entry.
  [[ -n ${_history_failed-} && -n ${HISTFILE-} ]] || return 0
  _history_flush_failure
  fc -AI "$HISTFILE"
}

add-zsh-hook zshaddhistory _history_filter
add-zsh-hook precmd _history_result
add-zsh-hook zshexit _history_save_exit

# Keep the normal shared history for Ctrl-R and arrow keys. Only offer
# autosuggestions for commands observed to succeed (whole-line exit code).
if (( $+functions[_zsh_autosuggest_fetch_suggestion] )); then
  typeset -ga _successful_commands
  ZSH_AUTOSUGGEST_STRATEGY=(successful)

  _suggest_capture() {
    typeset -g _suggest_pending=$1
  }

  _suggest_refresh() {
    local rc=$? line=${_suggest_pending-}
    unset _suggest_pending
    [[ -n ${HISTFILE-} && $HISTFILE != /dev/null && $SAVEHIST -gt 0 ]] || return 0
    # Use Zsh's private history stack for quoting, locking and trimming.
    # It automatically restores the main history when this hook returns.
    fc -p -a "$HISTFILE.success" 2500 2000 || return 0
    if (( rc == 0 )) && [[ -n $line && $line != ' '* ]]; then
      print -sr -- "$line"
    fi
    # Array expansion can omit the current (newest) history event.
    _successful_commands=("${history[$HISTCMD]-}" "${(@)history}")
    return 0
  }

  _zsh_autosuggest_strategy_successful() {
    emulate -L zsh
    local prefix=${(b)1}
    typeset -g suggestion=${_successful_commands[(r)${prefix}*]}
  }

  add-zsh-hook preexec _suggest_capture
  add-zsh-hook precmd _suggest_refresh
fi

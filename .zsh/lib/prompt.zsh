# ==== VCS support
autoload -Uz vcs_info

# enable VCS systems
zstyle ':vcs_info:*' enable git svn

# Enable parameter expansion, command substitution, and arithmetic expansion
# in the prompt
setopt prompt_subst

# http://zsh.sourceforge.net/Doc/Release/User-Contributions.html#Version-Control-Information
zstyle ':vcs_info:*' check-for-changes true
zstyle ':vcs_info:*' unstagedstr '*' # display this when there are unstaged changes
zstyle ':vcs_info:*' stagedstr '+'   # display this when there are staged changes
zstyle ':vcs_info:*' actionformats '[%b%|%a%c%u%]%f'
zstyle ':vcs_info:*' formats ':%b%c%u%f'
# Treat percent signs in branch names as literal prompt text.
zstyle ':vcs_info:git+set-message:*' hooks format-git-branch
+vi-format-git-branch() {
  hook_com[branch]=${hook_com[branch]//\%/%%}
}


zstyle ':vcs_info:(sv[nk]|bzr):*' branchformat '%b%F{1}:%F{3}%r'
# Keep the last result in the same directory while vcs_info runs in a
# subshell. Only the line editor updates the visible prompt.
autoload -Uz add-zsh-hook

_prompt_vcs_close() {
  [[ -n ${_prompt_vcs_fd-} ]] || return 0
  zle -F "$_prompt_vcs_fd" 2>/dev/null
  exec {_prompt_vcs_fd}<&-
  unset _prompt_vcs_fd
}

_prompt_vcs_ready() {
  local result
  # A pipe may report hangup together with its final data.
  IFS= read -r -u "$1" result || result=''
  _prompt_vcs_close
  [[ $PWD == "$_prompt_vcs_dir" ]] || return 0
  if [[ $result != "$vcs_info_msg_0_" ]]; then
    typeset -g vcs_info_msg_0_=$result
    zle reset-prompt
  fi
}

# Read just HEAD before drawing the prompt. Linked worktrees and submodules
# store a gitdir pointer in .git. Leave unusual layouts to vcs_info.
_prompt_git_head() {
  local dir=${PWD:A} gitdir=${GIT_DIR-} head
  if [[ -z $gitdir ]]; then
    while [[ ! -e $dir/.git ]]; do
      [[ $dir != / ]] || return 1
      dir=${dir:h}
    done
    gitdir=$dir/.git
    if [[ -f $gitdir && -r $gitdir ]]; then
      IFS= read -r head < "$gitdir" || return 1
      [[ $head == 'gitdir: '* ]] || return 1
      gitdir=${head#gitdir: }
      [[ $gitdir == /* ]] || gitdir=$dir/$gitdir
    fi
  fi
  [[ -f $gitdir/HEAD && -r $gitdir/HEAD ]] || return 1
  IFS= read -r head < "$gitdir/HEAD" || return 1
  [[ $head == 'ref: refs/heads/'* ]] || return 1
  REPLY=${head#ref: refs/heads/}
}

_prompt_vcs_start() {
  _prompt_vcs_close
  if [[ ! -o zle ]]; then
    vcs_info
    return
  fi
  local REPLY=''
  (( $+commands[git] )) && _prompt_git_head
  if [[ $PWD != "${_prompt_vcs_dir-}" || $REPLY != "${_prompt_vcs_branch-}" ]]; then
    typeset -g _prompt_vcs_dir=$PWD _prompt_vcs_branch=$REPLY
    typeset -g vcs_info_msg_0_=''
    [[ -n $REPLY ]] && vcs_info_msg_0_=":${REPLY//\%/%%}%f"
  fi
  exec {_prompt_vcs_fd}< <(
    vcs_info </dev/null >/dev/null 2>&1
    print -r -- "$vcs_info_msg_0_"
  )
  zle -F "$_prompt_vcs_fd" _prompt_vcs_ready
}

add-zsh-hook precmd _prompt_vcs_start
add-zsh-hook preexec _prompt_vcs_close

# ==== Colors
autoload -Uz colors && colors
export LSCOLORS="Gxfxcxdxbxegedabagacad"

# Find the option for using colors in ls, depending on the version: Linux or BSD
ls --color -d . &>/dev/null 2>&1 && alias ls='ls --color=tty' || alias ls='ls -G'

# ==== Notifications
setopt nobeep # avoid beeping

# ==== Prompt
autoload -Uz promptinit && promptinit
PROMPT='[%{$fg[red]%}%n%{$fg[yellow]%}@%m%{$reset_color%} %c%{$fg[cyan]%}${vcs_info_msg_0_}%{$reset_color%}]%# '
SPROMPT="Correct $fg[red]%R$reset_color to $fg[green]%r$reset_color [(y)es (n)o (a)bort (e)dit]? "

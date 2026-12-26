#!/usr/bin/env zsh
# Read-only setup inventory. Do not source dotfiles or run optional tools.
emulate -L zsh
root=${0:A:h}
zsh_home=${ZDOTDIR:-$HOME}

report() {
  printf '  %-23s %-15s %s\n' "$1" "$2" "$3"
}

check_config() {
  if [[ ! -e $2 ]]; then
    report "$1" missing "See README.md"
  elif [[ $2 -ef $root/$1 ]]; then
    report "$1" linked
  else
    report "$1" separate "Different file or checkout"
  fi
}

check_plugin() {
  if [[ -s $root/$2 ]]; then
    report "$1" present
  else
    report "$1" missing "From checkout: git submodule update --init -- $3"
  fi
}

check_tool() {
  if (( $+commands[$1] )); then
    report "$1" available "$2"
  else
    report "$1" missing "$2"
  fi
}

print 'Configuration links'
check_config .zshrc "$zsh_home/.zshrc"
check_config .inputrc "$HOME/.inputrc"
check_config .editrc "$HOME/.editrc"
check_config .vimrc "$HOME/.vimrc"
check_config .vim "$HOME/.vim"
check_config .tmux.conf "$HOME/.tmux.conf"
if [[ $OSTYPE == darwin* ]]; then
  check_config .zprofile "$zsh_home/.zprofile"
fi

print '\nPlugins in this checkout'
plugins=.vim/pack/dotfiles/start
check_plugin zsh-autosuggestions .zsh/lib/zsh-autosuggestions/zsh-autosuggestions.zsh .zsh/lib/zsh-autosuggestions
check_plugin Tabular "$plugins/tabular/plugin/Tabular.vim" "$plugins/tabular"
check_plugin vim-elixir "$plugins/vim-elixir/syntax/elixir.vim" "$plugins/vim-elixir"

print '\nPrograms on PATH'
for tool in git vim vi less tmux; do
  check_tool "$tool"
done

print '\nOptional features'
check_tool fzf 'Ctrl-R history search in a new configured Zsh'
check_tool hostmux 'SSH sessions in tmux'
if (( $+commands[hostmux] )); then
  # Mirror the extra search paths in .zsh/lib/completion.zsh without loading it.
  dirs=(~/.zsh-completions /opt/homebrew/share/zsh/site-functions
        /opt/homebrew/opt/zsh-completions/share/zsh-completions
        /usr/local/share/zsh/site-functions /usr/local/share/zsh-completions
        /usr/share/zsh/vendor-completions "${fpath[@]}")
  definitions=("${^dirs[@]}"/_hostmux(N-.))
  if (( $#definitions )); then
    report 'hostmux completion' available 'SSH destinations, options and layouts'
  else
    report 'hostmux completion' fallback 'SSH destinations only (missing _hostmux)'
  fi
fi
check_tool jq 'JSON processing'
check_tool quarkus 'Lazy completion'
check_tool omnidiff 'Interactive file comparison'
if (( $+commands[git] && $+commands[omnidiff] )); then
  if [[ $(git config --get diff.tool 2>/dev/null) == omnidiff &&
        -n $(git config --get difftool.omnidiff.cmd 2>/dev/null) ]]; then
    report 'git difftool' configured 'OmniDiff in current Git context'
  else
    report 'git difftool' optional 'See README.md to enable OmniDiff'
  fi
fi
nvm_root=${NVM_DIR:-$HOME/.nvm}
scripts=("$nvm_root/nvm.sh")
if [[ $OSTYPE == darwin* && $nvm_root == "$HOME/.nvm" ]]; then
  scripts+=(/opt/homebrew/opt/nvm/nvm.sh /usr/local/opt/nvm/nvm.sh)
fi
nvm_state=missing
for script in "${scripts[@]}"; do
  if [[ -r $script && -s $script ]]; then
    nvm_state=present
    break
  fi
done
report nvm "$nvm_state" 'Lazy loading from nvm.sh'
for tool in node npm npx; do
  bins=("$nvm_root"/versions/node/v<->.<->.<->/bin/$tool(N-*))
  if (( $+commands[$tool] )); then
    report "$tool" available 'On PATH'
  elif (( $#bins )) && [[ $nvm_state == present ]]; then
    report "$tool" 'via NVM' 'Installed outside PATH'
  else
    report "$tool" missing
  fi
done
print '\nMissing optional items can be ignored. Nothing was installed or changed.'

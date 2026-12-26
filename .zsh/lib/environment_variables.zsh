# Respect machine-specific defaults, including an explicit empty LESS.
export GOPATH=${GOPATH:-$HOME/go}

if [[ -n ${VISUAL-} || -n ${EDITOR-} ]]; then
  export EDITOR=${EDITOR:-$VISUAL}
  export VISUAL=${VISUAL:-$EDITOR}
elif (( $+commands[vim] )); then
  export EDITOR=vim VISUAL=vim
elif (( $+commands[vi] )); then
  export EDITOR=vi VISUAL=vi
fi

if (( $+commands[less] )); then
  export PAGER=${PAGER-less}
  export LESS=${LESS--Ri}
fi

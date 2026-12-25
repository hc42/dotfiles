# Use the active keymap so the user's Vi or Emacs editing mode is preserved.
# Bind common escape sequences as well as terminal-specific variants.
# Minimal terminals may have no terminfo entry for a key.
_dotfiles_bind_keys() {
  local widget=$1 key
  shift
  for key in "$@"; do
    [[ -n $key ]] || continue
    bindkey "$key" "$widget"
  done
}

# Up/Down search for the typed prefix and leave the cursor at the end.
autoload -Uz history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
_dotfiles_bind_keys history-beginning-search-backward-end '^[[A' '^[OA' "${terminfo[kcuu1]-}"
_dotfiles_bind_keys history-beginning-search-forward-end  '^[[B' '^[OB' "${terminfo[kcud1]-}"
bindkey '^R' history-incremental-search-backward

# Home, End, forward Delete and Shift+Tab.
_dotfiles_bind_keys beginning-of-line '^[[H' '^[OH' '^[[1~' "${terminfo[khome]-}"
_dotfiles_bind_keys end-of-line      '^[[F' '^[OF' '^[[4~' "${terminfo[kend]-}"
_dotfiles_bind_keys delete-char '^[[3~' "${terminfo[kdch1]-}"
_dotfiles_bind_keys reverse-menu-complete '^[[Z' "${terminfo[kcbt]-}"

# Move by word with Meta+B/F, Alt+Left/Right or Ctrl+Left/Right.
_dotfiles_bind_keys backward-word '^[b' '^[[1;3D' '^[[1;5D' "${terminfo[kLFT5]-}"
_dotfiles_bind_keys forward-word  '^[f' '^[[1;3C' '^[[1;5C' "${terminfo[kRIT5]-}"

# Edit the command line in $VISUAL or $EDITOR with Ctrl+X E or Ctrl+X Ctrl+E.
autoload -Uz edit-command-line
zle -N edit-command-line
_dotfiles_bind_keys edit-command-line '^Xe' '^X^E'

unfunction _dotfiles_bind_keys

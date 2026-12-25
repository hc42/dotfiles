# Load configuration modules
for config_file in ~/.zsh/lib/*.zsh(N); do
  source "$config_file"
done
unset config_file

# Load machine-specific configuration
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

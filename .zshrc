# Keep the first occurrence when modules or child shells extend PATH.
typeset -U PATH path

# Resolve the symlink once so the checkout can live anywhere.
for config_file in "${${(%):-%x}:A:h}"/.zsh/lib/*.zsh(N); do
  source "$config_file"
done
unset config_file

# Load machine-specific configuration
if [[ -f ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi

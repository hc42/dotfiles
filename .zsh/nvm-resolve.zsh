# Shared by the command wrappers and npm completion. Return the bin directory in REPLY.
_nvm_resolve_bin() {
  emulate -L zsh
  setopt extendedglob
  local tool=$1 root dir wanted spec i alias_file prefix node version bin
  local -a bins
  root=${NVM_DIR:-$HOME/.nvm}
  dir=$PWD
  while [[ $dir != / && ! -f $dir/.nvmrc ]]; do
    dir=${dir:h}
  done
  wanted=''
  if [[ -f $dir/.nvmrc && -r $dir/.nvmrc ]]; then
    IFS= read -r wanted < "$dir/.nvmrc"
    wanted=${wanted%%\#*}
    wanted=${wanted//[[:space:]]/}
  fi

  # Numeric glob order handles 24.9 vs 24.10 without spawning sort.
  bins=("$root"/versions/node/v<->.<->.<->/bin/node(Nn-*))
  for spec in "$wanted" 'lts/*' node; do
    [[ -n $spec ]] || continue
    for i in {1..5}; do
      [[ $spec == (lts/|)[a-zA-Z0-9._*-]## && $spec != *..* ]] || break
      alias_file="$root/alias/$spec"
      [[ -f $alias_file && -r $alias_file ]] || break
      spec=$(<"$alias_file")
      spec=${spec//[[:space:]]/}
    done
    prefix=${spec#v}
    [[ $prefix == (node|stable|<->|<->.<->|<->.<->.<->) ]] || continue
    for node in "${(@Oa)bins}"; do
      version=${node:h:h:t}
      [[ $prefix == (node|stable) || $version == v"$prefix"(|.*) ]] || continue
      bin=${node:h}
      [[ -x $bin/$tool ]] || break
      REPLY=$bin
      return 0
    done
  done
  return 1
}

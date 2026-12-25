### Dotfiles

## Setup

# clone repository
git clone ...
git submodule init
git submodule update --depth 1

# setup vim
mkdir ~/.vimbackup
rm ~/.vimrc
ln -s .vimrc ~/.vimrc
rm -r ~./vim
ln -s .vim ~/.vim

# setup zsh
rm ~/.zshrc
ln -s .zshrc ~/.zshrc
mkdir -p ~/.zsh/cache
ln -s .zsh/lib ~/.zsh/lib

# setup ssh config
rm ~/.ssh/config
ln -s .ssh/config ~/.ssh/config

# setup tmux
rm ~/.tmux.conf
ln -s .tmux.conf ~/.tmux.conf

## Lazy Zsh completion

Type `quarkus creat` and press **Tab** to complete `quarkus create`.
The first completion may take a moment. Opening a shell or running a
command without pressing Tab never starts the completion generator.

### Add a command

Add a line to the end of [lazy-completion.zsh](.zsh/lib/lazy-completion.zsh)
for all machines, or to `~/.zshrc.local` for one machine. The plugin loads
after `compinit`. It skips commands missing from `PATH` at startup.

```zsh
# lazy_completion <command> <generator arguments...>
lazy_completion quarkus completion  # runs: quarkus completion
# Example for a CLI that generates Zsh code with "mycli completion zsh"
# lazy_completion mycli completion zsh
```

Use a trusted CLI whose generator prints a script that registers the command
via `compdef` when sourced, either directly or through `bashcompinit`.
A file containing only a `#compdef` directive and a function definition
needs a different loading method. Remove any previous startup call to the
same generator and open a new shell.

### Refresh the cache

Each Tab checks the executable's resolved path, modification time, inode
and size. If any change, the plugin regenerates the script, even in an
open shell. Otherwise it reuses the loaded handler or reads the cached
script in a new shell.

If only a JAR behind the launcher changes, or you change the generator
arguments, delete the cached script and restart Zsh to clear the in-memory
handler. The next Tab rebuilds the cache.

```zsh
rm -f -- "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions/quarkus.zsh"
exec zsh
```

## Optional NVM support

[The NVM module](.zsh/lib/nvm.zsh) uses an existing `$NVM_DIR/nvm.sh`
(default `~/.nvm/nvm.sh`) or Homebrew's NVM on macOS. It does not install
anything. Set a custom `NVM_DIR` before loading the modules. Without NVM,
ordinary command lookup applies. With NVM alone, `nvm` is available on
demand. Only installed Node tools get wrappers.

In a new shell, try `node -v` in different projects. The wrappers also work
for child processes that inherit this shell's PATH. They read the first
line of the nearest `.nvmrc` on each call, supporting numeric prefixes and
NVM alias files. The fallback is the local `lts/*` alias, then the newest
installed Node. A missing version never triggers a download. An explicit
`nvm use` puts that version ahead of the wrappers for the current shell.

Press Tab after `npm ` to load npm's bundled completion script. Its handler
is reused in memory until the script path or modification time changes.

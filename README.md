# Dotfiles

## Zsh setup

Target systems are macOS on Apple Silicon, Ubuntu desktops and FreeBSD
servers. The configuration uses the Zsh already on the machine.

For a new checkout, run the following from your home directory. If you
already have a `~/.zshrc`, back it up or merge your settings first. The
link command below leaves an existing file or link in place.

```sh
git clone https://github.com/hc42/dotfiles.git "$HOME/.dotfiles"
ln -s "$HOME/.dotfiles/.zshrc" "$HOME/.zshrc"
```

The [interactive startup file](.zshrc) follows its own symlink and loads
[the modules](.zsh/lib) in filename order. No separate `~/.zsh` link is
required. Existing links can stay. Keep the NVM wrappers and resolver
next to `lib` in the checkout.

- **Local settings** go in `~/.zshrc.local`, which loads last. Set variables
  needed before module loading, such as a custom `NVM_DIR`, in the login
  environment.
- **Homebrew on macOS** can use the optional [.zprofile](.zprofile).
  If you already have a login profile, keep it and avoid running
  `brew shellenv` twice.
- **Autosuggestions** use an optional Git submodule. After a pull, run
  the submodule command below to match the version pinned in this repo.
- **Caches** live in `${XDG_CACHE_HOME:-$HOME/.cache}/zsh`. Keep the main
  history and the successful-command history in your home directory.

```sh
# Optional, when there is no existing login profile
ln -s "$HOME/.dotfiles/.zprofile" "$HOME/.zprofile"

# Optional, for autosuggestions
git -C "$HOME/.dotfiles" submodule update --init -- .zsh/lib/zsh-autosuggestions
```

Open a new login shell to test the setup. The Node wrappers use
`/usr/bin/env -S zsh -f` so Zsh must be on PATH.

## Vim and tmux

These links are independent of the Zsh setup. Check existing files and
directories first. Skip links that already exist.

Vim 8 and newer automatically load Tabular and vim-elixir from
`pack/dotfiles/start` once the optional submodules are initialized.
vim-elixir provides syntax highlighting and indentation for Elixir.
Vim loads Dragvisuals and SortWords directly from `~/.vim/plugin`.

Vim uses filetype-specific indentation. JSON, YAML (including Ansible),
JavaScript, TypeScript, Elixir, XML and shell scripts use two spaces.
Java uses four spaces. Makefile recipes use literal tabs.

```sh
git -C "$HOME/.dotfiles" submodule update --init -- .vim/pack/dotfiles/start
ln -s "$HOME/.dotfiles/.vimrc" "$HOME/.vimrc"
ln -s "$HOME/.dotfiles/.vim" "$HOME/.vim"
ln -s "$HOME/.dotfiles/.tmux.conf" "$HOME/.tmux.conf"
```

Vim creates private subdirectories under `~/.vimbackup` for swap files,
temporary write backups and persistent undo history (when supported).
After reopening a saved file, press `u` to undo or `Ctrl-R` to redo.
Undo history can retain deleted text. Use `:setlocal noundofile` before
saving sensitive files to prevent further history writes. Files opened
under `/tmp`, `/var/tmp` or `$TMPDIR` skip persistent undo by default.

### Vim shortcuts

In normal mode, press Space followed by `t` for a new tab, `e` to show the
current buffer in another tab, `q` to close the current window or `d` to
start an `:edit` command in the current file's directory. F5/F6 switch to
the previous/next tab and F7/F8 to the next/previous buffer.

Vim uses its built-in search motions and Ctrl shortcuts. It does not
automatically load a project's local `.vimrc`.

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

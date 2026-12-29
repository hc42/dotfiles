# Dotfiles

These are my terminal settings for macOS on Apple Silicon, Ubuntu desktops
and FreeBSD servers. I use Zsh for interactive work, tmux for local and SSH
sessions, and Vim for editing files in the terminal.

The basic setup links one file into your home directory. You can use the
other configurations independently and add plugins as needed. The shell
uses tools already installed on the machine.

[Basic setup](#basic-setup) · [Tools and settings](#tools-and-settings) ·
[Updates](#updates)

## Basic setup

### 1. Clone the repository

You need Git and Zsh for the basic setup. Run the following as your regular
user. If you already have this checkout, skip the clone.

```sh
git clone https://github.com/hc42/dotfiles.git "$HOME/.dotfiles"
```

### 2. Link Zsh

Review any existing configuration before creating links. Skip files that
are already linked. Back up or merge other files and directories first,
especially `~/.vim` if you choose the Vim setup below.

```sh
ln -s "$HOME/.dotfiles/.zshrc" "$HOME/.zshrc"
```

Start a new Zsh login shell with `zsh -l`. The [startup file](.zshrc)
follows its symlink and loads the [Zsh modules](.zsh/lib) in filename
order. You do not need a separate `~/.zsh` link.

### 3. Check the setup

```sh
zsh -f "$HOME/.dotfiles/check.zsh"
```

Run this [read-only check](check.zsh) from any directory. It reports links,
plugin files, programs on PATH and Node tools installed through NVM.
Git settings reflect the current directory. A separate configuration
may load the dotfiles manually, so the check cannot tell what a running
shell or editor has loaded. Missing optional tools are fine.
The check also reports `jq`, which works in JSON pipelines without any
additional configuration.

## Tools and settings

| Tool | What changes |
| --- | --- |
| [Zsh](#zsh) | Git prompt, shared history, autosuggestions and optional fzf search |
| [tmux](#tmux) | Splits, copy mode, nested sessions and optional [hostmux](#hostmux-optional) |
| [Vim](#vim) | Filetype settings, shortcuts, plugins and persistent undo |
| [Readline and libedit](#readline-and-libedit) | Prefix search in other interactive programs |
| [Editor and pager](#editor-and-pager) | Editor fallback and search settings for less |
| [Git and OmniDiff](#git-and-omnidiff) | Optional interactive comparison with `git difftool` |
| [Quarkus](#quarkus-and-lazy-completion) | On-demand completion with a disk cache |
| [NVM and npm](#nvm-and-npm) | Project-specific Node versions and lazy npm completion |

### Zsh

The [prompt](.zsh/lib/prompt.zsh) reads the Git branch before displaying
the command line. The working tree check runs in the background. A `+`
marks staged changes and a `*` marks unstaged changes.

The [history filter](.zsh/lib/history.zsh) skips simple unknown commands.
For selected tools, it also checks whether a failed command is immediately
followed by a likely typo correction in the same directory. Shells share
`~/.zsh_history`. Optional autosuggestions draw from successful commands
in `~/.zsh_history.success`.

| Keys | Action |
| --- | --- |
| Up / Down | Search history for the prefix you typed |
| Ctrl-R | Search history with fzf if available, otherwise use Zsh's incremental search |
| Ctrl-X then E | Edit the command line in your editor |
| Ctrl-Left / Ctrl-Right | Move by word in terminals that send these keys |

With **fzf** on PATH when Zsh starts, type part of a command and press
Ctrl-R. Enter copies the selection into the command line for editing.
Escape cancels. The picker starts only when you press Ctrl-R.

To enable **autosuggestions**, initialize the plugin and start a new shell.

```sh
git -C "$HOME/.dotfiles" submodule update --init -- .zsh/lib/zsh-autosuggestions
```

**Local settings** go in `~/.zshrc.local`, which loads last. Set variables
needed by modules, such as a custom `NVM_DIR`, in the login environment.
Keep private settings outside this public repository.

On macOS, the optional [.zprofile](.zprofile) initializes **Homebrew**.
If you have a login profile, keep it and avoid running `brew shellenv`
twice. Otherwise you can link the supplied profile.

```sh
ln -s "$HOME/.dotfiles/.zprofile" "$HOME/.zprofile"
```

### tmux

```sh
ln -s "$HOME/.dotfiles/.tmux.conf" "$HOME/.tmux.conf"
```

The [tmux configuration](.tmux.conf) numbers windows and panes from 1.
The status bar gives the window list priority as the terminal narrows.
Mouse support and vi-style copy mode are enabled.

Press Ctrl-B, release it, then press the key below.

| Key | Action |
| --- | --- |
| `h` / `v` | Split side by side / top and bottom in the current directory |
| `c` / `n` / `p` | Create a window / go to the next or previous window |
| `s` | Choose a session |
| Enter | Enter copy mode. Use Space to start selecting and Enter to copy |
| `P` | Paste the tmux buffer |
| Ctrl-B | Send the prefix to a nested tmux session |
| `R` | Reload the configuration |

For an existing server, run `tmux source-file ~/.tmux.conf` once to load
these bindings. Over SSH, clipboard access depends on terminal support.
The internal tmux buffer remains available.

#### hostmux (optional)

[hostmux](https://github.com/hukl/hostmux) opens SSH connections in separate
tmux panes. On macOS, install it with `brew install hukl/tap/hostmux` and
start a new Zsh session. Use your own SSH aliases in place of the examples.

```sh
hostmux -l tiled server-a server-b
```

Type `hostmux serv` or `hostmux user@serv` and press Tab. Zsh looks up
destinations on demand using its SSH completion. Hostnames stay in your
local SSH files. With the bundled `_hostmux` file, Tab also completes
options and layouts such as `hostmux -l til`. Without it, only destination
completion is provided. Run `check.zsh` to see which mode is available.

### Vim

```sh
ln -s "$HOME/.dotfiles/.vimrc" "$HOME/.vimrc"
ln -s "$HOME/.dotfiles/.vim" "$HOME/.vim"
```

The [Vim configuration](.vimrc) uses two spaces for JSON, YAML (including
Ansible), JavaScript, TypeScript, Elixir, XML and shell scripts. Java uses
four spaces. Makefile recipes use literal tabs.

Vim loads Dragvisuals and SortWords from `~/.vim/plugin`. For Tabular and
Elixir syntax highlighting and indentation, initialize the optional packages.
Vim 8 and newer load them automatically on startup.

```sh
git -C "$HOME/.dotfiles" submodule update --init -- .vim/pack/dotfiles/start
```

| Normal mode keys | Action |
| --- | --- |
| Space then `t` | Open a new tab |
| Space then `e` | Show the current buffer in another tab |
| Space then `q` | Close the current window |
| Space then `d` | Start an `:edit` command in the current file's directory |
| F5 / F6 | Previous / next tab |
| F7 / F8 | Next / previous buffer |

Vim keeps its built-in search motions and Ctrl shortcuts. It does not
automatically load a project's local `.vimrc`.

Vim creates private subdirectories under `~/.vimbackup` for swap files,
temporary write backups and persistent undo history (when supported).
After reopening a saved file, press `u` to undo or `Ctrl-R` to redo.
Undo history can retain deleted text. Use `:setlocal noundofile` before
saving sensitive files to prevent further history writes. Files opened
under `/tmp`, `/var/tmp` or `$TMPDIR` skip persistent undo by default.

### Readline and libedit

To search history by the prefix you typed, press Up or Down. For programs
that load GNU Readline or libedit settings, link the matching files once.
Check for existing files first and merge local settings if necessary.

```sh
ln -s "$HOME/.dotfiles/.inputrc" "$HOME/.inputrc"
ln -s "$HOME/.dotfiles/.editrc" "$HOME/.editrc"
```

Readline also keeps system defaults from `/etc/inputrc` where present,
ignores case for filename completion and lists ambiguous matches on the
first Tab. Zsh uses its own key bindings.

### Editor and pager

Zsh keeps existing editor choices. If only one of `VISUAL` and `EDITOR`
is set, it supplies the other. Otherwise Vim is preferred, followed by vi.
When less is available, unset `PAGER` and `LESS` default to `less` and
`-Ri` for ANSI colors and case-insensitive searches with lowercase patterns.
Applications such as Git also inherit these options. Override them in
`~/.zshrc.local` as needed.

The repository's [EditorConfig file](.editorconfig) applies only inside this checkout.
Leave it in place instead of linking it into your home directory.

### Git and OmniDiff

Try OmniDiff with `git difftool -x omnidiff`. To make
it the default for `git difftool`, add this include once at the end of
your local `~/.gitconfig`. The [included file](git/omnidiff.config) affects
only the diff tool. Skip it to keep your current default.

```gitconfig
[include]
    path = ~/.dotfiles/git/omnidiff.config
```

With this include, `git difftool` falls back to `diff -u` if OmniDiff is
missing. Explicit `--tool` choices and ordinary `git diff` are unaffected.
Remove the include to undo the change.

### Quarkus and lazy completion

Zsh stores completion caches under `${XDG_CACHE_HOME:-$HOME/.cache}/zsh`.
Type `quarkus creat` and press **Tab** to complete `quarkus create`.
The first completion may take a moment. Opening a shell or running a
command without pressing Tab never starts the completion generator.

#### Quarkus installed with JBang

Run `command -v quarkus` in Zsh. If the launcher exists in JBang's bin
directory but Zsh cannot find it, add this to `~/.zshrc.local` and open
a new shell.

```zsh
if [[ -x ${JBANG_DIR:-$HOME/.jbang}/bin/quarkus ]]; then
  path+=("${JBANG_DIR:-$HOME/.jbang}/bin")
fi
```

If Tab still fails, run `quarkus completion > /dev/null` to check for
launcher errors. The completion hook suppresses generator diagnostics.

#### Add a command

Add a line to the end of [lazy-completion.zsh](.zsh/lib/lazy-completion.zsh)
for all machines, or to `~/.zshrc.local` for one machine. The plugin loads
after `compinit`. It looks up the command on Tab, so later changes to
`PATH` also work. Missing tools use normal shell completion.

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

#### Refresh the cache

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

### NVM and npm

[The NVM module](.zsh/lib/nvm.zsh) uses an existing `$NVM_DIR/nvm.sh`
(default `~/.nvm/nvm.sh`) or Homebrew's NVM on macOS. It does not install
anything. Set a custom `NVM_DIR` before loading the modules. Without NVM,
ordinary command lookup applies. With NVM alone, `nvm` is available on
demand. Only installed Node tools get wrappers.

Keep the wrappers and resolver next to `lib` in the checkout. The wrappers
use `/usr/bin/env -S zsh -f`, so Zsh must be on PATH.

In a new shell, try `node -v` in different projects. The wrappers also work
for child processes that inherit this shell's PATH. They read the first
line of the nearest `.nvmrc` on each call, supporting numeric prefixes and
NVM alias files. The fallback is the local `lts/*` alias, then the newest
installed Node. A missing version never triggers a download. An explicit
`nvm use` puts that version ahead of the wrappers for the current shell.

Press Tab after `npm ` to load npm's bundled completion script. Its handler
is reused in memory until the script path or modification time changes.

## Updates

Pull the latest changes and update the plugins you have initialized to
the versions pinned in the repository.

```sh
git -C "$HOME/.dotfiles" pull --ff-only
git -C "$HOME/.dotfiles" submodule sync --recursive
git -C "$HOME/.dotfiles" submodule update --recursive
```

Start a new login shell and reopen Vim to pick up changes. In tmux,
press Ctrl-B then `R` to reload. Run the [setup check](#3-check-the-setup)
again to see which optional components are available.

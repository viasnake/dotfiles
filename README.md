# dotfiles

Personal terminal (zsh + Pure) and AI agent (Codex, OpenCode 2) settings for macOS, Linux, and WSL.

## Setup

Install the prerequisites for your OS before running the installer.

**Debian / Ubuntu (including WSL)**

```sh
sudo apt update
sudo apt install bash ca-certificates curl git build-essential
```

**Fedora**

```sh
sudo dnf install bash ca-certificates curl git gcc glibc-devel zsh
```

**macOS**

```sh
xcode-select --install
```

Wait for the Command Line Tools installation to finish (skip if already installed). Use [Homebrew](https://brew.sh/) 7+ if `zsh` needs to be installed.

On other Linux distributions, install Bash, curl, Git, a C compiler/linker (`cc`), and zsh with the native package manager. The installer handles zsh on Debian/Ubuntu and Rust through mise. If you use Alacritty, install Alacritty and the `Firge35Nerd Console` font separately.

From the repository in an interactive terminal:

```sh
./install.sh install    # Default: deploy configs, install tools, and initialize missing local files
./install.sh update     # Update tools within pinned versions
./install.sh reinstall  # Reinstall tools
./install.sh uninstall  # Remove managed configs only (alias: remove)
```

- Existing files are diffed and backed up to `*.backup.*/original` before replacement or removal.
- To change pinned tool versions, edit `config/mise/config.toml`.

## Local settings

| File | Purpose |
| --- | --- |
| `~/.gitconfig.local` | Git identity and machine-local Git settings |
| `~/.ssh/config.local` | SSH hosts and key paths |
| `~/.config/env.local` | Shared Bash / zsh environment variables |

## Shell & terminal recording

- Interactive Bash sessions hand off to `zsh`; non-interactive and `-c` commands keep their original shell. To stay in Bash, run `DOTFILES_NO_ZSH=1 bash`.
- Interactive sessions and Alacritty record screen output via `termlog` (run `termlog status` to check; view logs from another session to avoid re-recording them).
- To disable recording for shell sessions, add `export DOTFILES_NO_TERMLOG=1` to `~/.config/env.local`. For Alacritty, set `[terminal.shell]` `args = ["-lc", "exec env DOTFILES_NO_TERMLOG=1 zsh"]`.
- Run `auth ssh` to load SSH keys from Bitwarden into `ssh-agent`; `auth` shows login status. SSH tries agent keys by default. For hosts that require a specific key, set `IdentityFile` and `IdentitiesOnly yes` in `~/.ssh/config.local`.

## AI agents

- Installs Codex, OpenCode 2, and the bundled `ja-writing-humanizer` skill (for Codex and OpenCode).
- Authentication, sessions, and MCP servers are managed per machine or project (for OpenCode 2, layer MCP servers via project `opencode.json(c)` or `OPENCODE_CONFIG` in `~/.config/env.local`).
- Optional Codex SQLite diagnostic log suppression (requires `sqlite3`):

```sh
bash script/tools.sh codex-disable-logging "$HOME/.codex/logs_2.sqlite"
```

# dotfiles

Personal terminal (zsh + Pure) and AI agent (Codex, OpenCode 2) settings for macOS, Linux, and WSL.

## Setup

Requires Git, curl, Bash, a C linker, and an interactive terminal. macOS uses Homebrew 7+; Debian-family Linux / WSL uses `apt` (install `zsh` beforehand on other Linux distributions). If you use Alacritty, install Alacritty and the `Firge35Nerd Console` font separately.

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
- Run `auth` to load SSH keys from Bitwarden into `ssh-agent` (syncing `~/.ssh/*.pub` for `IdentitiesOnly yes`) and view login status (`auth --help` for subcommands).

## AI agents

- Installs Codex, OpenCode 2, and the bundled `ja-writing-humanizer` skill (for Codex and OpenCode).
- Authentication, sessions, and MCP servers are managed per machine or project (for OpenCode 2, layer MCP servers via project `opencode.json(c)` or `OPENCODE_CONFIG` in `~/.config/env.local`).
- Optional Codex SQLite diagnostic log suppression (requires `sqlite3`):

```sh
bash script/tools.sh codex-disable-logging "$HOME/.codex/logs_2.sqlite"
```

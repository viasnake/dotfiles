# Record human-operated terminals when termlog is available, never -c commands.
if [[ -o interactive && -t 0 && -t 1 && -z ${ZSH_EXECUTION_STRING+x} \
  && ${DOTFILES_NO_TERMLOG:-0} != 1 && ${TERMLOG_ACTIVE:-0} != 1 \
  && -x "$HOME/.local/bin/termlog" ]]; then
  dotfiles_zsh=(zsh)
  if [[ -o login ]]; then
    dotfiles_zsh+=(-l)
  fi
  if [[ -t 2 && -z ${NO_COLOR+x} ]]; then
    printf '\033[1;31m[REC]\033[0m \033[2mrecording this terminal (screen output is saved)\033[0m\n' >&2
  else
    printf '[REC] recording this terminal (screen output is saved)\n' >&2
  fi
  exec "$HOME/.local/bin/termlog" run -- "${dotfiles_zsh[@]}"
fi

HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY

bindkey -e

autoload -Uz compinit
compinit
zstyle ':completion:*' menu select

dotfiles_pure_dir="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/pure"
if [[ -d "$dotfiles_pure_dir" ]]; then
  fpath+=("$dotfiles_pure_dir")
  autoload -Uz promptinit
  promptinit
  prompt pure
  RPROMPT='%F{242}%*%f'
fi
unset dotfiles_pure_dir

if command -v mise >/dev/null 2>&1; then
  dotfiles_init="$(mise activate zsh)" && eval "$dotfiles_init"
  unset dotfiles_init
fi

if command -v zoxide >/dev/null 2>&1; then
  dotfiles_init="$(zoxide init zsh --cmd cd)" && eval "$dotfiles_init"
  unset dotfiles_init
fi

if command -v fzf >/dev/null 2>&1; then
  dotfiles_init="$(fzf --zsh)" && eval "$dotfiles_init"
  unset dotfiles_init
fi

if command -v ghq >/dev/null 2>&1 && command -v fzf >/dev/null 2>&1; then
  dotfiles_ghq_cd() {
    local repo
    repo="$(ghq list --full-path | fzf --query="$LBUFFER")"
    if [[ -n "$repo" ]]; then
      BUFFER="cd ${(q)repo}"
      zle accept-line
    fi
    zle reset-prompt
  }
  zle -N dotfiles_ghq_cd
  bindkey '^g' dotfiles_ghq_cd
fi

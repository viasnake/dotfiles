# shellcheck shell=bash
# Load tool paths before the interactive guard for SSH / agent commands.
. "$HOME/.config/shell/env.sh"

case $- in
  *i*) ;;
  *) return ;;
esac

if [[ ${DOTFILES_DEFER_BASHRC:-0} == 1 ]]; then
  return
fi

# Only hand a human-operated terminal to zsh, never a command passed with -c.
if [[ -t 0 && -t 1 && -z ${BASH_EXECUTION_STRING+x} && ${DOTFILES_NO_ZSH:-0} != 1 ]] \
  && command -v zsh >/dev/null 2>&1; then
  dotfiles_zsh=(zsh)
  if shopt -q login_shell; then
    dotfiles_zsh+=(-l)
  fi
  if [[ ${DOTFILES_NO_TERMLOG:-0} != 1 && -x "$HOME/.local/bin/termlog" ]]; then
    if [[ ${TERMLOG_ACTIVE:-0} != 1 ]]; then
      if [[ -t 2 && -z ${NO_COLOR+x} ]]; then
        printf '\033[1;31m[REC]\033[0m \033[2mrecording this terminal (screen output is saved)\033[0m\n' >&2
      else
        printf '[REC] recording this terminal (screen output is saved)\n' >&2
      fi
    fi
    # termlog validates and reuses an inherited recorder instead of nesting one.
    exec "$HOME/.local/bin/termlog" run -- "${dotfiles_zsh[@]}"
  fi
  exec "${dotfiles_zsh[@]}"
fi

HISTCONTROL=ignoreboth
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s histappend checkwinsize

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

if [[ -f "$HOME/.bash_aliases" ]]; then
  # shellcheck source=/dev/null
  . "$HOME/.bash_aliases"
fi

if ! shopt -oq posix; then
  if [[ -f /usr/share/bash-completion/bash_completion ]]; then
    # shellcheck source=/dev/null
    . /usr/share/bash-completion/bash_completion
  fi
fi

if command -v mise >/dev/null 2>&1; then
  dotfiles_init="$(mise activate bash)" && eval "$dotfiles_init"
  unset dotfiles_init
fi

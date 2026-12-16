#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common/runtime.sh"

prompt_yes_no() {
  local prompt="$1" default="$2" answer
  while true; do
    read -r -p "$prompt" answer || answer="$default"
    answer="${answer:-$default}"
    case "$answer" in
      y|Y) return 0 ;;
      n|N) return 1 ;;
    esac
  done
}

write_atomic_file() {
  local target="$1" mode="$2" content="$3" temporary
  mkdir -p "$(dirname "$target")"
  temporary="$(mktemp "${target}.tmp.XXXXXX")"
  if ! { printf '%s' "$content" > "$temporary" && chmod "$mode" "$temporary" && mv -f "$temporary" "$target"; }; then
    rm -f "$temporary"
    return 1
  fi
}

setup_gitconfig_local() {
  local target="$HOME/.gitconfig.local" git_name git_email content
  if [[ -e "$target" || -L "$target" ]]; then
    return 0
  fi

  printf '\ndotfiles: configure %s (leave blank to skip)\n' "$target"
  read -r -p 'Git user.name: ' git_name || git_name=''
  if [[ -z "$git_name" ]]; then
    log_info "skipped $target"
    return 0
  fi
  read -r -p 'Git user.email: ' git_email || git_email=''
  if [[ -z "$git_email" ]]; then
    log_info "skipped $target"
    return 0
  fi

  printf -v content '[user]\n  name = %s\n  email = %s\n' "$git_name" "$git_email"
  write_atomic_file "$target" 644 "$content"
  log_info "created $target"
}

select_public_key() {
  local pub_files=("$@") chosen='' fzf_status=0 name
  if [[ "${#pub_files[@]}" -eq 1 ]]; then
    name="$(basename "${pub_files[0]}")"
    if prompt_yes_no "Use $name for github.com in ~/.ssh/config.local? [Y/n] " y; then
      printf '%s\n' "$name"
    fi
    return 0
  fi

  if command -v fzf >/dev/null 2>&1; then
    chosen="$(for name in "${pub_files[@]}"; do basename "$name"; done \
      | fzf --prompt='SSH public key for github.com (Esc to skip) > ')" || fzf_status=$?
    if [[ "$fzf_status" -eq 0 && -n "$chosen" ]]; then
      printf '%s\n' "$chosen"
    fi
    return 0
  fi

  local index=1 selection
  printf 'Select SSH public key for github.com (blank to skip):\n' >&2
  for name in "${pub_files[@]}"; do
    printf '  %d) %s\n' "$index" "$(basename "$name")" >&2
    index=$((index + 1))
  done
  read -r -p 'Choice: ' selection || selection=''
  if [[ "$selection" =~ ^[0-9]+$ ]] && (( selection >= 1 && selection <= ${#pub_files[@]} )); then
    basename "${pub_files[$((selection - 1))]}"
  fi
}

setup_ssh_config_local() {
  local target="$HOME/.ssh/config.local"
  if [[ -e "$target" || -L "$target" ]]; then
    return 0
  fi

  printf '\ndotfiles: configure %s\n' "$target"
  shopt -s nullglob
  local pub_files=("$HOME/.ssh/"*.pub)
  shopt -u nullglob

  if [[ -x "$HOME/.local/bin/auth" ]]; then
    local default_load=y prompt_load='Load SSH keys from Bitwarden now? [Y/n] '
    if [[ "${#pub_files[@]}" -gt 0 ]]; then
      default_load=n
      prompt_load='Load SSH keys from Bitwarden now? [y/N] '
    fi
    if prompt_yes_no "$prompt_load" "$default_load"; then
      "$HOME/.local/bin/auth" ssh
      shopt -s nullglob
      pub_files=("$HOME/.ssh/"*.pub)
      shopt -u nullglob
    fi
  fi

  if [[ "${#pub_files[@]}" -eq 0 ]]; then
    log_info "skipped $target (no ~/.ssh/*.pub found)"
    return 0
  fi

  local key_name content
  key_name="$(select_public_key "${pub_files[@]}")"
  if [[ -z "$key_name" ]]; then
    log_info "skipped $target"
    return 0
  fi

  printf -v content 'Host github.com\n  User git\n  IdentityFile ~/.ssh/%s\n' "$key_name"
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  write_atomic_file "$target" 600 "$content"
  log_info "created $target"
}

main() {
  require_no_arguments 'bash script/local.sh' "$@"
  if [[ ( -e "$HOME/.gitconfig.local" || -L "$HOME/.gitconfig.local" ) \
    && ( -e "$HOME/.ssh/config.local" || -L "$HOME/.ssh/config.local" ) ]]; then
    return 0
  fi
  require_terminal 'Local settings setup'
  setup_tool_path
  setup_gitconfig_local
  setup_ssh_config_local
}

main "$@"

# Preserve the machine's existing login environment.
if [ -f "$HOME/.profile" ]; then
  # .profile may source .bashrc; defer interactive setup until .bash_profile sources .bashrc.
  DOTFILES_DEFER_BASHRC=1 . "$HOME/.profile"
fi
. "$HOME/.bashrc"

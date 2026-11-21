# Read by every zsh (interactive or not, login or not), so keep it fast and silent.
# Nix goes here so scripts, `zsh -c`, and early .zshrc code (e.g. oh-my-zsh's
# update check) see Nix's tools instead of the older system ones in /usr/bin.

typeset -U path  # nested shells re-source this; keep PATH free of duplicates

# Linux: single-user Nix
if [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
  . "$HOME/.nix-profile/etc/profile.d/nix.sh"
fi

# macOS: Determinate Nix (multi-user daemon). Login shells then run
# /etc/zprofile's path_helper, which moves /usr/bin back to the front,
# so ~/.zprofile re-prepends Nix afterwards.
if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
  unset __ETC_PROFILE_NIX_SOURCED
  . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
fi

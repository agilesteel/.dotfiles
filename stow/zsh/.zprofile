# macOS: /etc/zprofile's path_helper (just before this file) moves /usr/bin ahead of
# Nix, so put Nix back in front. The "already loaded" flag set by ~/.zshenv, or
# inherited from a parent shell, would make nix-daemon.sh skip it, so clear it first.
if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
  typeset -U path
  unset __ETC_PROFILE_NIX_SOURCED
  source '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
fi

# Interactive login shells read ~/.zshrc on their own right after this file,
# so only source it for non-interactive login shells (e.g. `zsh -lc ...`).
if [[ ! -o interactive && -f "$HOME/.zshrc" ]] ; then
  source "$HOME/.zshrc"
fi

if [ -f "$HOME/.local/.zprofile" ] ; then
  source "$HOME/.local/.zprofile"
fi

# Added by OrbStack: command-line tools and integration
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

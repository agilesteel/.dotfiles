# macOS: /etc/zprofile's path_helper (just before this file) moves /usr/bin ahead of
# Nix and ~/.local/bin, so re-source ~/.zshenv to put them back in front.
if [ -x /usr/libexec/path_helper ]; then
  source "$HOME/.zshenv"
fi

if [ -f "$HOME/.local/.zprofile" ] ; then
  source "$HOME/.local/.zprofile"
fi

# Added by OrbStack: command-line tools and integration
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

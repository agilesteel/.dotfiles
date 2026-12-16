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
# so ~/.zprofile re-sources this file afterwards.
if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
  unset __ETC_PROFILE_NIX_SOURCED
  . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
fi

# User bin folders. `typeset -U path` above keeps re-sourcing duplicate-free;
# prepending an existing entry moves it to the front.
if [ -d "$HOME/bin" ]; then
  # npm global installs go here; the env var works on a fresh machine without ~/.npmrc
  export NPM_CONFIG_PREFIX="$HOME/bin/.npm-global"
  path+=("$HOME/bin" "$NPM_CONFIG_PREFIX/bin")
fi
[ -d "$HOME/.local/bin" ] && path=("$HOME/.local/bin" $path)
[ -d "$HOME/.local/share/coursier/bin" ] && path+=("$HOME/.local/share/coursier/bin")
[ -d "$HOME/Library/Application Support/Coursier/bin" ] && path+=("$HOME/Library/Application Support/Coursier/bin")

# Java
if [ -e "$HOME/.nix-profile/bin/java" ]; then
  export JAVA_HOME="${$(readlink -f "$HOME/.nix-profile/bin/java")%/bin/java}"
fi

export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:-
-Dconfig.override_with_env_vars=true
-Djava.net.preferIPv4Stack=true
-Duser.timezone=UTC
}"

# Linux: some sessions (e.g. a multiplexer server started outside a login) lack
# XDG_RUNTIME_DIR, so `systemctl --user` can't find the user manager's socket.
if [ -z "$XDG_RUNTIME_DIR" ] && [ -d "/run/user/$UID" ]; then
  export XDG_RUNTIME_DIR="/run/user/$UID"
fi

export LANG="C.UTF-8"

export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

# Editor: nvim, else vim
if (( $+commands[nvim] )); then
  export EDITOR=$commands[nvim]
elif (( $+commands[vim] )); then
  export EDITOR=$commands[vim]
fi
export VISUAL=$EDITOR SUDO_EDITOR=$EDITOR

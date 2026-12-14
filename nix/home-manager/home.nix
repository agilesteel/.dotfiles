{
  config,
  lib,
  pkgs,
  ...
}:
let
  scala =
    with pkgs;
    [
      coursier
      giter8
      metals
      sbt
      scala-cli
      scalafmt
    ]
    # bloop has no aarch64-linux build upstream
    ++ lib.optional bloop.meta.available bloop;
  scalaNative = with pkgs; [
    boehmgc
    clang
    libunwind
    zlib
  ];
in
{
  home = {
    homeDirectory = if pkgs.stdenv.hostPlatform.isLinux then "/home/vlad" else "/Users/vlad";

    packages =
      with pkgs;
      [
        asciiquarium
        bat
        bottom
        btop
        cachix
        claude-code
        cmatrix
        cocogitto
        coreutils
        cowsay
        curl
        delta
        direnv
        direnv-instant
        dive
        docker
        docker-compose
        doggo
        doppler
        duf
        dust
        eza
        fastfetch
        fd
        figlet
        fx
        fzf
        gh
        git
        glow
        gping
        graphviz
        gum
        herdr
        htop
        ipfetch
        jdk
        jq
        just
        k9s
        keychain
        kubectl
        lazydocker
        lazygit
        less
        lolcat
        lua51Packages.luarocks
        lua51Packages.tree-sitter-cli
        mosh
        ncdu
        neovim
        ngrok
        nix-direnv
        nixd
        nnn
        nodejs-preferred
        nvd
        ookla-speedtest
        openssl
        posting
        ripgrep
        ripgrep-all
        scc
        sd
        sl
        sshs
        starship
        stow
        tailspin
        teleport
        tig
        tree
        unzip
        wget
        wget2
        xdg-utils
        zip
        zsh
      ]
      ++ scala
      ++ scalaNative;

    stateVersion = "25.05";
    username = "vlad";
  };

  programs.home-manager.enable = true;
}

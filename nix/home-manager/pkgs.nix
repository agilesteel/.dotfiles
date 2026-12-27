nixpkgs: nixpkgsForJava: nixpkgsForFrequentUpdates: direnv-instant: system:
let
  mangling = {
    java = "graalvm-ce";
    nodejs = "nodejs_26";
  };

  pkgsForJava = import nixpkgsForJava {
    inherit system;
  };

  graalvm = pkgsForJava.graalvmPackages.${mangling.java};

  overlays =
    let
      # These track the frequently updated nixpkgs rather than the pinned one.
      # The nodejs injection is claude-code's; herdr takes no nodejs argument.
      frequentUpdatesOverlay =
        final: prev:
        let
          overlays = [
            (_: _: { nodejs = final.${mangling.nodejs}; })

            # herdr isn't in the binary cache, so it and its zig_0_16 build
            # locally. Clang 23 (darwin stdenv) makes incompatible-pointer-types
            # an error, which breaks zig's C bootstrap (zig2.c). Drop once
            # nixpkgs fixes zig_0_16 upstream.
            (_: prev: {
              zig_0_16 = prev.zig_0_16.overrideAttrs (old: {
                env = (old.env or { }) // {
                  NIX_CFLAGS_COMPILE = toString (old.env.NIX_CFLAGS_COMPILE or "")
                    + " -Wno-error=incompatible-pointer-types";
                };
              });
            })
          ];
          pkgsForFrequentUpdates = import nixpkgsForFrequentUpdates {
            inherit system overlays;
            config.allowUnfree = true;
          };
        in
        {
          inherit (pkgsForFrequentUpdates) claude-code herdr;
        };

      direnvInstantOverlay = _: _: {
        direnv-instant = direnv-instant.packages.${system}.default;
      };

      direnvOverlay = _: prev: {
        direnv = prev.direnv.overrideAttrs (_: {
          doCheck = false;
        });
      };

      # Only the nodejs installed in home.nix: overriding `nodejs` itself would
      # change every package that builds with it, which then misses the binary
      # cache and gets built locally.
      nodejsOverlay = final: _: {
        nodejs-preferred = final.${mangling.nodejs};
      };

      # Every scala tool in nixpkgs takes a `jre` argument resolved against the
      # final package set, so setting jdk/jre here is enough: bloop, coursier,
      # giter8, metals, sbt, scala-cli and scalafmt all run on graal.
      javaOverlay = _: _: {
        jdk = graalvm;
        jre = graalvm;
      };
    in
    [
      direnvInstantOverlay
      direnvOverlay
      frequentUpdatesOverlay
      javaOverlay
      nodejsOverlay
    ];

  pkgs = import nixpkgs {
    inherit system overlays;

    config = {
      allowUnfree = true;
      allowUnfreePredicate = _: true;
    };
  };
in
pkgs

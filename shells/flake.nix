{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      jdk = pkgs.jdk21;
      py = pkgs.python314;

      kmp-lsp = pkgs.rustPlatform.buildRustPackage rec {
        pname = "kmp-lsp";
        version = "0.28.2";
        src = pkgs.fetchFromGitHub {
          owner = "Hessesian";
          repo = "kmp-lsp";
          tag = "v${version}";
          hash = "sha256-9pUDwfZ8QrwhVtxCnH2sm+KaQB1dhQRALVFMVGGV+uQ=";
        };
        cargoHash = "sha256-6GNgH3DpYHhWlMlsAg014j2zFx2v/YifXo612eF84Oo=";
        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [ pkgs.zstd ];
        preBuild = ''
          unset JEMALLOC_OVERRIDE
        '';
        doCheck = false;
      };
      ktrs = pkgs.rustPlatform.buildRustPackage rec {
        pname = "ktrs";
        version = "0.6.0";
        src = pkgs.fetchFromGitHub {
          owner = "Hexay";
          repo = "ktrs";
          tag = "v${version}";
          hash = "sha256-SGjwO5pJchieafDxThjSZDXAKrnavDOtpgWjTqF1PU0=";
        };
        cargoHash = "sha256-3KCDGOi3Sg6tILYUWKwJC0fE4BNSnkcyvro64MVYM04=";
        doCheck = false;
      };
      jvmPackages = with pkgs; [
        (pkgs.gradle_9.override { java = jdk; })
        jdk
        kmp-lsp
        ktrs
        kotlin
        ripgrep
        fd
        pkg-config
        zlib
        zlib.dev
      ];

      pythonPackages = with pkgs; [
        py
        uv
        ruff
        basedpyright
        pyright
        ripgrep
        fd
      ];
      pythonHook = ''
        export UV_PYTHON_DOWNLOADS=never
        export LD_LIBRARY_PATH="${
          pkgs.lib.makeLibraryPath [
            pkgs.stdenv.cc.cc.lib
            pkgs.zlib
          ]
        }''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
        if [ ! -d .venv ]; then
          uv venv
        fi
        source .venv/bin/activate
      '';

      nodePackages = with pkgs; [
        nodejs
        bun
        pnpm
        typescript
        vtsls
        biome
        ripgrep
        fd
      ];

      postgressPackages = [ pkgs.postgresql ];
      postgressHook = ''
        PG_NAME="$(basename "$PWD")"
        export PGDATA="$HOME/.local/share/pg/$PG_NAME/data"
        export PGHOST="''${XDG_RUNTIME_DIR:-/tmp}/pg-$PG_NAME"
        mkdir -p "$PGHOST"
        if [ ! -d "$PGDATA" ]; then
          mkdir -p "$(dirname "$PGDATA")"
          initdb --no-locale -E UTF8 >/dev/null
          printf "unix_socket_directories = '%s'\nlisten_addresses = '''\n" "$PGHOST" >> "$PGDATA/postgresql.conf"
        fi
      '';
    in
    {

      packages.${system} = { inherit kmp-lsp ktrs; };

      devShells.${system} = {
        jvm = pkgs.mkShell { packages = jvmPackages; };
        python = pkgs.mkShell {
          packages = pythonPackages;
          buildInputs = [
            pkgs.zlib
            pkgs.zlib.dev
          ];
          shellHook = pythonHook;
        };
        js = pkgs.mkShell {
          packages = nodePackages;

          env.npm_config_manage_package_manager_versions = "false";
        };

        postgress = pkgs.mkShell {
          packages = postgressPackages;
          shellHook = postgressHook;
        };

        jvm-postgress = pkgs.mkShell {
          packages = jvmPackages ++ postgressPackages;
          shellHook = postgressHook;
        };
      };
    };
}

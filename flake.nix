{
  description = "tree-sitter-logos — Logos grammar, WASM parser, and editor checks";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # The language this grammar follows; its fixtures are the parse corpus.
    logos-zero = {
      url = "github:LiGoldragon/logos-zero/750804a0b434367d558c5fd5ab0a198effc6ccd2";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, logos-zero }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forSystems = function:
        nixpkgs.lib.genAttrs systems (system:
          function {
            inherit system;
            pkgs = import nixpkgs { inherit system; };
          });
    in
    {
      packages = forSystems ({ pkgs, ... }:
        let
          wasiCompiler = pkgs.pkgsCross.wasi32.stdenv.cc;
          wasiSdk = pkgs.runCommand "tree-sitter-logos-wasi-sdk" {
            nativeBuildInputs = [ pkgs.makeWrapper ];
          } ''
            mkdir -p "$out/bin"
            makeWrapper ${wasiCompiler}/bin/wasm32-unknown-wasi-clang \
              "$out/bin/wasm32-unknown-wasi-clang" \
              --prefix PATH : ${pkgs.lib.makeBinPath [ wasiCompiler pkgs.llvmPackages.lld ]}
            ln -s ${pkgs.llvmPackages.lld}/bin/wasm-ld "$out/bin/wasm-ld"
          '';
        in
        {
          default = pkgs.stdenv.mkDerivation {
            pname = "tree-sitter-logos";
            version = "0.4.0";
            src = ./.;

            nativeBuildInputs = [
              pkgs.coreutils
              pkgs.emacs
              pkgs.file
              pkgs.findutils
              pkgs.gnugrep
              pkgs.nodejs
              pkgs.tree-sitter
            ];

            buildPhase = ''
              runHook preBuild
              export HOME="$TMPDIR"
              export TREE_SITTER_WASI_SDK_PATH="${wasiSdk}"
              tree-sitter generate
              tree-sitter test
              find test/fixtures ${logos-zero}/fixtures ${logos-zero}/*.logos \
                  -name '*.logos' -print0 \
                | xargs -0 -n1 tree-sitter parse --quiet \
                > "$TMPDIR/logos-fixture-parse.log" 2>&1
              if grep -E 'ERROR|MISSING' "$TMPDIR/logos-fixture-parse.log"; then
                cat "$TMPDIR/logos-fixture-parse.log"
                exit 1
              fi
              emacs --batch -Q -L editors/emacs \
                -f batch-byte-compile editors/emacs/logos-ts-mode.el
              rm -f editors/emacs/*.elc
              tree-sitter build --wasm -o tree-sitter-logos.wasm
              file tree-sitter-logos.wasm | grep WebAssembly
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall
              mkdir -p "$out"
              cp -R grammar.js package.json README.md LICENSE tree-sitter.json \
                src queries editors test tree-sitter-logos.wasm "$out/"
              runHook postInstall
            '';
          };
        });

      checks = forSystems ({ pkgs, system, ... }: {
        default = self.packages.${system}.default;
      });

      devShells = forSystems ({ pkgs, ... }: {
        default = pkgs.mkShell {
          packages = [
            pkgs.emacs
            pkgs.nodejs
            pkgs.tree-sitter
          ];
        };
      });
    };
}

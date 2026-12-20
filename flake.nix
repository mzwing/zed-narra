{
  description = "Narra language support for Zed";

  nixConfig = {
    extra-substituters = ["https://nix-cache.service.mzwing.eu.org"];
    extra-trusted-public-keys = ["nix-cache.service.mzwing.eu.org-1:ZI+74ziFu8O5j5jSAz45VTPo09uLYH7O8F2dBYBQYsk="];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tree-sitter-narra = {
      url = "github:mzwing/tree-sitter-narra";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    rust-overlay,
    tree-sitter-narra,
  }: let
    forAllSystems = nixpkgs.lib.genAttrs [
      "x86_64-linux"
      "aarch64-linux"
      # x86_64-darwin: dropped by nixpkgs 26.11
      "aarch64-darwin"
    ];
    mkRustToolchain = pkgs:
      (rust-overlay.lib.mkRustBin {} pkgs.buildPackages).stable.latest.minimal.override {
        targets = ["wasm32-wasip2"];
      };
    mkPackage = pkgs:
      pkgs.callPackage ./package.nix {
        rustToolchain = mkRustToolchain pkgs;
        tree-sitter-narra-src = tree-sitter-narra;
      };
  in {
    packages = forAllSystems (system: let
      zed-narra = mkPackage nixpkgs.legacyPackages.${system};
    in {
      inherit zed-narra;
      default = zed-narra;
    });

    overlays.default = final: _prev: {
      zed-narra = mkPackage final;
    };

    checks = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      inherit (pkgs) lib;
      treeSitterNarra = tree-sitter-narra.packages.${system}.tree-sitter-narra;
    in {
      inherit (self.packages.${system}) zed-narra;

      queries =
        pkgs.runCommand "zed-narra-queries" {
          nativeBuildInputs = [pkgs.tree-sitter];
        } (
          lib.optionalString (tree-sitter-narra ? rev) ''
            grep -Fqx 'rev = "${tree-sitter-narra.rev}"' ${./extension.toml}
          ''
          + ''
            diff -u ${tree-sitter-narra}/queries/highlights.scm ${./languages/narra/highlights.scm}
            for query in ${./languages/narra}/*.scm; do
              tree-sitter query \
                --lib-path ${treeSitterNarra}/parser \
                --lang-name narra \
                --quiet \
                "$query" \
                ${tree-sitter-narra}/test/highlight/basics.nra
            done
            touch "$out"
          ''
        );

      tests = pkgs.stdenv.mkDerivation {
        name = "zed-narra-tests";

        src = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [
            ./Cargo.lock
            ./Cargo.toml
            ./src
          ];
        };

        cargoDeps = pkgs.rustPlatform.importCargoLock {
          lockFile = ./Cargo.lock;
        };

        nativeBuildInputs = [
          pkgs.rustPlatform.cargoSetupHook
          (mkRustToolchain pkgs)
        ];

        dontConfigure = true;

        buildPhase = ''
          runHook preBuild
          cargo test --locked --offline
          runHook postBuild
        '';

        installPhase = ''
          runHook preInstall
          touch "$out"
          runHook postInstall
        '';
      };
    });
  };
}

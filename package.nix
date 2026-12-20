{
  lib,
  lld,
  pkgsCross,
  rustPlatform,
  rustToolchain,
  stdenv,
  tree-sitter-narra-src,
}: let
  manifest = lib.importTOML ./extension.toml;
  # Invoke directly so the cross cc-wrapper setup hooks do not shadow host stdenv.cc
  wasiClang = lib.getExe pkgsCross.wasi32.stdenv.cc;
in
  stdenv.mkDerivation {
    pname = "zed-narra";
    inherit (manifest) version;

    src = lib.fileset.toSource {
      root = ./.;
      fileset = lib.fileset.unions [
        ./Cargo.lock
        ./Cargo.toml
        ./extension.toml
        ./languages
        ./src
      ];
    };

    cargoDeps = rustPlatform.importCargoLock {
      lockFile = ./Cargo.lock;
    };

    nativeBuildInputs = [
      lld
      rustPlatform.cargoSetupHook
      rustToolchain
    ];

    dontConfigure = true;
    # Native strip fails on wasm artifacts
    dontStrip = true;

    buildPhase = ''
      runHook preBuild

      cargo build --release --target wasm32-wasip2 --locked --offline

      mkdir -p grammars
      grammar_sources=("${tree-sitter-narra-src}/src/parser.c")
      if [[ -f "${tree-sitter-narra-src}/src/scanner.c" ]]; then
        grammar_sources+=("${tree-sitter-narra-src}/src/scanner.c")
      fi
      "${wasiClang}" -fPIC -shared -Os \
        -Wl,--export=tree_sitter_narra \
        -Wl,--max-memory=4294967296 \
        -I "${tree-sitter-narra-src}/src" \
        -o grammars/narra.wasm \
        "''${grammar_sources[@]}"

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      install -Dm644 extension.toml "$out/extension.toml"
      install -Dm644 target/wasm32-wasip2/release/zed_narra.wasm "$out/extension.wasm"
      install -Dm644 grammars/narra.wasm "$out/grammars/narra.wasm"
      cp -r languages "$out/languages"

      runHook postInstall
    '';

    meta = {
      inherit (manifest) description;
      homepage = manifest.repository;
      license = lib.licenses.mit;
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    };
  }

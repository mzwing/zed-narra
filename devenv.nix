{
  inputs,
  pkgs,
  ...
}: let
  treeSitterNarra = inputs.tree-sitter-narra.packages.${pkgs.stdenv.hostPlatform.system}.tree-sitter-narra;
in {
  env = {
    TREE_SITTER_NARRA_LIB = "${treeSitterNarra}/parser";
    TREE_SITTER_NARRA_REV = inputs.tree-sitter-narra.rev;
    TREE_SITTER_NARRA_SRC = "${inputs.tree-sitter-narra}";
  };

  languages.rust = {
    enable = true;
    channel = "stable";
    targets = ["wasm32-wasip2"];
    components = [
      "rustc"
      "cargo"
      "clippy"
      "rustfmt"
      "rust-analyzer"
      "rust-src"
    ];
    mold.enable = pkgs.stdenv.hostPlatform.isLinux;
  };

  packages = [
    pkgs.actionlint
    pkgs.alejandra
    pkgs.cargo-nextest
    pkgs.deadnix
    pkgs.sccache
    pkgs.shellcheck
    pkgs.shfmt
    pkgs.statix
    pkgs.tree-sitter
    inputs.nox.packages.${pkgs.stdenv.hostPlatform.system}.nox
  ];

  scripts.lint.exec = ''
    set -euo pipefail
    pids=()
    status=0
    for script in "$DEVENV_ROOT"/scripts/lint/*.sh; do
      bash "$script" &
      pids+=("$!")
    done
    for pid in "''${pids[@]}"; do
      wait "$pid" || status=$?
    done
    exit "$status"
  '';

  enterTest = ''
    rustc --version
    cargo nextest --version
    sccache --version
    rust-analyzer --version
    tree-sitter --version
    nox --help >/dev/null
    cargo test --locked
    cargo build --release --target wasm32-wasip2 --locked
    lint
  '';
}

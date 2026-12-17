{
  inputs,
  pkgs,
  ...
}: let
  treeSitterNarra = inputs.tree-sitter-narra.packages.${pkgs.stdenv.hostPlatform.system}.tree-sitter-narra;
in {
  env = {
    # Keep nightly Cargo flags out of .cargo/config.toml so Zed's stable toolchain can build the extension
    CARGO_BUILD_RUSTFLAGS = "-Z unstable-options --jobs-frontend=0";
    CARGO_PROFILE_RELEASE_RUSTFLAGS = "-Z mir-opt-level=3";
    CARGO_UNSTABLE_CHECKSUM_FRESHNESS = "true";
    CARGO_UNSTABLE_FINE_GRAIN_LOCKING = "true";
    CARGO_UNSTABLE_GC = "true";
    CARGO_UNSTABLE_PROFILE_RUSTFLAGS = "true";
    CARGO_UNSTABLE_RUSTC_UNICODE = "true";
    CARGO_UNSTABLE_RUSTDOC_DEPINFO = "true";
    CARGO_UNSTABLE_RUSTDOC_MERGEABLE_INFO = "true";
    TREE_SITTER_NARRA_LIB = "${treeSitterNarra}/parser";
    TREE_SITTER_NARRA_REV = inputs.tree-sitter-narra.rev;
    TREE_SITTER_NARRA_SRC = "${inputs.tree-sitter-narra}";
  };

  languages.rust = {
    enable = true;
    channel = "nightly";
    targets = ["wasm32-wasip2"];
    components = [
      "rustc"
      "cargo"
      "clippy"
      "rustfmt"
      "rust-analyzer"
      "rust-src"
    ];
    # Cranelift lacks wasm32-wasip2 support; Wild only links the host target
    wild.enable = pkgs.stdenv.hostPlatform.isLinux;
  };

  packages = [
    pkgs.actionlint
    pkgs.alejandra
    pkgs.deadnix
    pkgs.shellcheck
    pkgs.shfmt
    pkgs.statix
    pkgs.tree-sitter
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
    rust-analyzer --version
    tree-sitter --version
    cargo test --locked
    cargo build --release --target wasm32-wasip2 --locked
    lint
  '';
}

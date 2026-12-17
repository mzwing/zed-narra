#!/usr/bin/env bash
#
# Checks Rust formatting, lints, and docs

set -euo pipefail

main() {
  cd "${DEVENV_ROOT}"
  local -a clippy_flags=(
    -D warnings
    -Z 'crate-attr=feature(strict_provenance_lints, non_exhaustive_omitted_patterns_lint, unqualified_local_imports, must_not_suspend)'
    -W implicit-provenance-casts
    -W non-exhaustive-omitted-patterns
    -W unqualified-local-imports
    -W must-not-suspend
  )
  cargo fmt --check
  cargo clippy --all-targets --locked -- "${clippy_flags[@]}"
  cargo clippy --target wasm32-wasip2 --locked -- "${clippy_flags[@]}"
  RUSTDOCFLAGS="-D warnings" cargo doc --no-deps --document-private-items --locked
}

main "$@"

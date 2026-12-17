#!/usr/bin/env bash
#
# Checks Rust formatting, lints, and docs

set -euo pipefail

main() {
  cd "${DEVENV_ROOT}"
  cargo fmt --check
  cargo clippy --all-targets --locked -- -D warnings
  cargo clippy --target wasm32-wasip2 --locked -- -D warnings
  RUSTDOCFLAGS="-D warnings" cargo doc --no-deps --document-private-items --locked
}

main "$@"

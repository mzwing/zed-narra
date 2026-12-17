#!/usr/bin/env bash
#
# Checks Zed query syntax and highlights parity with tree-sitter-narra

set -euo pipefail

main() {
  cd "${DEVENV_ROOT}"
  grep -Fqx "rev = \"${TREE_SITTER_NARRA_REV}\"" extension.toml
  diff -u "${TREE_SITTER_NARRA_SRC}/queries/highlights.scm" languages/narra/highlights.scm
  for query in languages/narra/*.scm; do
    tree-sitter query \
      --lib-path "${TREE_SITTER_NARRA_LIB}" \
      --lang-name narra \
      --quiet \
      "${query}" \
      "${TREE_SITTER_NARRA_SRC}/test/highlight/basics.nra"
  done
}

main "$@"

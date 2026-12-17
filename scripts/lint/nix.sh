#!/usr/bin/env bash
#
# Checks Nix formatting and lints

set -euo pipefail

main() {
  cd "${DEVENV_ROOT}"
  local -a nix_files
  mapfile -t nix_files < <(git ls-files --cached --others --exclude-standard '*.nix')
  alejandra --check "${nix_files[@]}"
  statix check
  deadnix --fail "${nix_files[@]}"
}

main "$@"

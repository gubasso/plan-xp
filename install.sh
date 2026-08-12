#!/usr/bin/env bash
# Install plan-xp without Nix, Make, or root when none of the three is wanted.
#
# It picks a prefix the way a user expects: root installs system-wide, a normal
# user installs under XDG paths in their home. PREFIX overrides both. Everything
# it writes is recorded in a manifest, and uninstall.sh removes exactly what the
# manifest names and nothing else.
set -euo pipefail
shopt -s inherit_errexit 2>/dev/null || true

# shellcheck source=./install-common.sh
source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)/install-common.sh"

main() {
  local force=0
  while [ "$#" -gt 0 ]; do
    case "$1" in
      -f | --force)
        force=1
        shift
        ;;
      -h | --help)
        cat <<'USAGE'
usage: install.sh [--force]

Installs the plan-xp command, its libraries, its data, its man page, and its
completion. Writes a manifest that uninstall.sh reads.

environment:
  PREFIX   install prefix. Defaults to /usr/local for root and to
           ${XDG_DATA_HOME:-$HOME/.local} for a normal user.
  DESTDIR  staging root prepended to every path. Empty by default.

options:
  -f, --force   overwrite files that already exist and are not ours
  -h, --help    this text
USAGE
        return 0
        ;;
      *) plan_xp::die 2 "unknown argument: $1" ;;
    esac
  done

  plan_xp::resolve_paths
  plan_xp::require_source_tree

  plan_xp::info "installing plan-xp $(plan_xp::version) to ${DESTDIR}${PREFIX}"

  if [ -e "${DESTDIR}${BINDIR}/plan" ] && [ "$force" -eq 0 ] && [ ! -f "$MANIFEST" ]; then
    plan_xp::die 1 \
      "${DESTDIR}${BINDIR}/plan exists and no manifest of ours claims it; re-run with --force to overwrite"
  fi

  plan_xp::mkdirs
  plan_xp::install_files
  plan_xp::write_manifest
  plan_xp::report_path

  plan_xp::info "done"
}

main "$@"

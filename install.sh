#!/usr/bin/env bash
# Install plan-xp, with or without Nix, with or without root.
#
# ADR-0017 makes this pair the only implementation of the install layout, so it
# serves the developer, the non-Nix user, and the packager alike: it picks a
# prefix the way a user expects — root system-wide, a normal user under
# $HOME/.local — while PREFIX and DESTDIR override that the way the GNU
# standards describe. Everything it writes is recorded in a manifest, and
# uninstall.sh removes exactly what the manifest names and nothing else.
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
           $HOME/.local for a normal user.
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

  # Every destination in a shared directory is checked, not just the command.
  # Guarding one path while writing four is an ownership claim the installer
  # cannot keep: a prefix holding a foreign check-plan, completion, or man page
  # but no `plan` would pass a single-path guard and be overwritten anyway.
  if [ "$force" -eq 0 ] && [ ! -f "$MANIFEST" ]; then
    local target
    while IFS= read -r target; do
      [ -e "${DESTDIR}${target}" ] || continue
      plan_xp::die 1 \
        "${DESTDIR}${target} exists and no manifest of ours claims it; re-run with --force to overwrite"
    done < <(plan_xp::shared_targets)
  fi

  plan_xp::mkdirs
  plan_xp::install_files
  plan_xp::write_manifest
  plan_xp::report_path

  plan_xp::info "done"
}

main "$@"

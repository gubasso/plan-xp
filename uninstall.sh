#!/usr/bin/env bash
# Remove a plan-xp installation, driven only by the manifest install.sh wrote.
#
# Nothing is removed that the manifest does not name. That is the whole safety
# property: an uninstall can never delete a file this project did not install,
# even when it shares a prefix with everything else on the system.
set -euo pipefail
shopt -s inherit_errexit 2>/dev/null || true

# shellcheck source=./install-common.sh
source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)/install-common.sh"

main() {
  local dry_run=0
  while [ "$#" -gt 0 ]; do
    case "$1" in
      -n | --dry-run)
        dry_run=1
        shift
        ;;
      -h | --help)
        cat <<'USAGE'
usage: uninstall.sh [--dry-run]

Removes exactly the paths recorded in the install manifest, then the manifest.

environment:
  PREFIX   the prefix the installation used. Must match the install.
  DESTDIR  staging root prepended to every path. Empty by default.

options:
  -n, --dry-run   print what would be removed and remove nothing
  -h, --help      this text
USAGE
        return 0
        ;;
      *) plan_xp::die 2 "unknown argument: $1" ;;
    esac
  done

  plan_xp::resolve_paths

  if [ ! -f "$MANIFEST" ]; then
    plan_xp::info "no manifest at $MANIFEST; nothing to uninstall"
    return 0
  fi

  # Read the whole manifest before removing anything: the data directory is
  # itself an entry, and it is where the manifest lives.
  local -a entries=()
  local entry
  while IFS= read -r entry; do
    [ -n "$entry" ] && entries+=("$entry")
  done <"$MANIFEST"

  local target removed=0
  for entry in "${entries[@]}"; do
    target="${DESTDIR}${entry}"
    if [ ! -e "$target" ]; then
      continue
    fi
    if [ "$dry_run" -eq 1 ]; then
      printf 'would remove %s\n' "$target"
      continue
    fi
    if [ -d "$target" ]; then
      rm -rf -- "$target"
    else
      rm -f -- "$target"
    fi
    removed=$((removed + 1))
  done

  if [ "$dry_run" -eq 1 ]; then
    return 0
  fi

  rm -f -- "$MANIFEST"
  # Prune only the directories this project created, and only when they are
  # already empty. rmdir refusing a non-empty directory is the safety here.
  rmdir -- "${DESTDIR}${DATADIR}" 2>/dev/null || true
  rmdir -- "${DESTDIR}${PREFIX}/libexec" 2>/dev/null || true

  plan_xp::info "removed $removed path(s) recorded for ${DESTDIR}${PREFIX}"
}

main "$@"

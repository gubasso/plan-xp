# shellcheck shell=bash
: 'desc: shared prefix resolution, file placement, and manifest handling for the installers'

# Both installers source this so the layout is written once. A second copy of a
# path list is the thing that lets an uninstall miss a file.

SOURCE_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT=plan-xp
PROGRAM=plan

plan_xp::info() { printf '%s: %s\n' "$PROJECT" "$*" >&2; }
plan_xp::warn() { printf '%s: warning: %s\n' "$PROJECT" "$*" >&2; }

plan_xp::die() { # die <code> <message...>
  local code="$1"
  shift
  printf '%s: error: %s\n' "$PROJECT" "$*" >&2
  exit "$code"
}

plan_xp::version() {
  tr -d '[:space:]' <"$SOURCE_DIR/VERSION"
}

# Root installs system-wide; a normal user installs under $HOME/.local. PREFIX
# overrides both, and DESTDIR stages any of them into an empty tree.
#
# The user prefix is $HOME/.local, not $XDG_DATA_HOME. XDG_DATA_HOME names a data
# root that defaults to $HOME/.local/share, so reading it as a prefix puts the
# command in a bin/ directory nothing adds to PATH as soon as a user exports the
# variable. $HOME/.local is the prefix the spec's own $HOME/.local/bin implies,
# and it is what makes the man page discoverable: man-db derives its manpath from
# PATH by testing ../share/man against each entry, which resolves only when bin/
# and share/ are siblings under one prefix.
plan_xp::resolve_paths() {
  DESTDIR="${DESTDIR:-}"
  if [ -z "${PREFIX:-}" ]; then
    if [ "$(id -u)" -eq 0 ]; then
      PREFIX=/usr/local
    else
      PREFIX="$HOME/.local"
    fi
  fi

  BINDIR="${BINDIR:-$PREFIX/bin}"
  LIBDIR="${LIBDIR:-$PREFIX/lib/$PROJECT}"
  LIBEXECDIR="${LIBEXECDIR:-$PREFIX/libexec/$PROJECT/commands}"
  DATADIR="${DATADIR:-$PREFIX/share/$PROJECT}"
  MAN1DIR="${MAN1DIR:-$PREFIX/share/man/man1}"
  COMPLETIONDIR="${COMPLETIONDIR:-$PREFIX/share/bash-completion/completions}"
  MANIFEST="${DESTDIR}${DATADIR}/install-manifest.txt"
}

# Every destination that lands in a directory shared with the rest of the system.
# bin/, man1/, and the bash-completion directory hold other projects' files, so a
# path there that already exists may not be ours. The rest of what is installed
# goes under a directory namespaced by the project name, which this project owns
# whole. The installer's ownership guard and the manifest both read this list, so
# a new shared destination cannot be added to one and missed by the other.
plan_xp::shared_targets() {
  printf '%s\n' \
    "$BINDIR/$PROGRAM" \
    "$MAN1DIR/$PROGRAM.1" \
    "$COMPLETIONDIR/$PROGRAM"
}

# Set by plan_xp::install_files. The man page is generated, so a checkout that
# never built it and has no scdoc installs no man page — and the manifest must
# then not claim one, or the uninstall deletes a stranger's plan.1.
MAN_INSTALLED=0

plan_xp::require_source_tree() {
  local required=(
    "$SOURCE_DIR/bin/$PROGRAM"
    "$SOURCE_DIR/libexec/plan-lint"
    "$SOURCE_DIR/lib/core.sh"
    "$SOURCE_DIR/libexec/commands"
    "$SOURCE_DIR/share/schema"
    "$SOURCE_DIR/VERSION"
  )
  local path
  for path in "${required[@]}"; do
    [ -e "$path" ] || plan_xp::die 1 "source tree is incomplete: $path is missing"
  done
}

plan_xp::mkdirs() {
  local dir
  for dir in "$BINDIR" "$LIBDIR" "$LIBEXECDIR" "$DATADIR" "$MAN1DIR" "$COMPLETIONDIR"; do
    mkdir -p -- "${DESTDIR}${dir}"
  done
}

plan_xp::install_files() {
  install -m 0755 "$SOURCE_DIR/bin/$PROGRAM" "${DESTDIR}${BINDIR}/$PROGRAM"
  # The checks are internal: under libexec/ they are reachable by the two verbs
  # that run them and by nothing on PATH, which is what makes bin/ one file.
  install -m 0755 "$SOURCE_DIR/libexec/plan-lint" \
    "${DESTDIR}$(dirname "$LIBEXECDIR")/plan-lint"

  local file
  # Discovered rather than enumerated, the same way the command files below are:
  # a library the program sources is a library the install has to place, and a
  # list here would go on naming the files it was written with while the entry
  # point failed to find the new one.
  for file in "$SOURCE_DIR"/lib/*.sh; do
    install -m 0644 "$file" "${DESTDIR}${LIBDIR}/"
  done

  for file in "$SOURCE_DIR"/libexec/commands/cmd_*.sh; do
    install -m 0644 "$file" "${DESTDIR}${LIBEXECDIR}/"
  done

  install -m 0644 "$SOURCE_DIR/VERSION" "${DESTDIR}${DATADIR}/VERSION"
  cp -R "$SOURCE_DIR/share/schema" "$SOURCE_DIR/share/init" "$SOURCE_DIR/share/example" \
    "${DESTDIR}${DATADIR}/"
  chmod -R a+rX "${DESTDIR}${DATADIR}"

  # The man page is generated, so an installer run from a checkout that never
  # built it should say so rather than silently ship no documentation.
  if [ -f "$SOURCE_DIR/man/$PROGRAM.1" ]; then
    install -m 0644 "$SOURCE_DIR/man/$PROGRAM.1" "${DESTDIR}${MAN1DIR}/$PROGRAM.1"
    MAN_INSTALLED=1
  elif command -v scdoc >/dev/null 2>&1; then
    scdoc <"$SOURCE_DIR/man/$PROGRAM.1.scd" >"${DESTDIR}${MAN1DIR}/$PROGRAM.1"
    MAN_INSTALLED=1
  else
    plan_xp::warn "no man/$PROGRAM.1 and no scdoc on PATH; the man page was not installed"
  fi

  install -m 0644 "$SOURCE_DIR/completions/$PROGRAM.bash" \
    "${DESTDIR}${COMPLETIONDIR}/$PROGRAM"
}

# Files first, then the directories this project owns whole. uninstall.sh walks
# the list in order, so a directory entry always comes after the files inside it.
plan_xp::write_manifest() {
  {
    printf '%s\n' "$BINDIR/$PROGRAM"
    [ "$MAN_INSTALLED" -eq 0 ] || printf '%s\n' "$MAN1DIR/$PROGRAM.1"
    printf '%s\n' "$COMPLETIONDIR/$PROGRAM"
    printf '%s\n' "$LIBDIR"
    printf '%s\n' "$(dirname "$LIBEXECDIR")"
    printf '%s\n' "$DATADIR"
  } >"$MANIFEST"
  plan_xp::info "manifest written to $MANIFEST"
}

plan_xp::report_path() {
  case ":${PATH}:" in
    *":${BINDIR}:"*) ;;
    *) plan_xp::warn "$BINDIR is not on PATH; add it to use '$PROGRAM' directly" ;;
  esac
}

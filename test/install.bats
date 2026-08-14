#!/usr/bin/env bats
# The installer pair. The property under test is symmetry: an uninstall removes
# exactly what the install recorded, and nothing else in the prefix.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  STAGE="$BATS_TEST_TMPDIR/stage"
  PREFIX_DIR="$STAGE/usr/local"
  mkdir -p "$STAGE"
  export STAGE PREFIX_DIR
}

@test "install: a staged install places every advertised path" {
  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh"
  assert_success

  assert_file_executable "$PREFIX_DIR/bin/plan"
  assert_file_executable "$PREFIX_DIR/libexec/plan-xp/plan-lint"
  assert_file_exist "$PREFIX_DIR/lib/plan-xp/core.sh"
  assert_file_exist "$PREFIX_DIR/lib/plan-xp/loader.sh"
  assert_file_exist "$PREFIX_DIR/lib/plan-xp/helpers.sh"
  assert_file_exist "$PREFIX_DIR/libexec/plan-xp/commands/cmd_help.sh"
  assert_file_exist "$PREFIX_DIR/libexec/plan-xp/commands/cmd_version.sh"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/VERSION"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/schema/plan-lane.schema.json"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/schema/plan-config.schema.json"
  # A schema a verb emits against is part of what the program ships, not an
  # extra: a consumer validating a payload needs the shape that produced it.
  assert_file_exist "$PREFIX_DIR/share/plan-xp/schema/plan-epic.schema.json"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/init/plan-xp.yml"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/example/.plan-xp.yml"
  assert_file_exist "$PREFIX_DIR/share/bash-completion/completions/plan"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/install-manifest.txt"
}

# The installed layout namespaces lib/ and libexec/ under the program name, which
# is a different shape from the checkout. This is what proves the entry point's
# two-layout resolution works rather than only happening to work in place.
@test "install: the installed binary runs from its installed layout" {
  env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh" > /dev/null 2>&1

  run "$PREFIX_DIR/bin/plan" version
  assert_success
  assert_output "$(tr -d '[:space:]' < "$PROJECT_DIR/VERSION")"

  run "$PREFIX_DIR/bin/plan" help
  assert_success
  assert_output --partial 'commands in this build:'
}

@test "install: the installed linter validates the installed worked example" {
  env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh" > /dev/null 2>&1

  run "$PREFIX_DIR/bin/plan" validate "$PREFIX_DIR/share/plan-xp/example/docs/plan"
  assert_success
}

@test "uninstall: removes exactly what the manifest names" {
  env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh" > /dev/null 2>&1

  # A file the installer did not put there must survive, which is the whole
  # reason the uninstall is manifest-driven rather than path-pattern-driven.
  mkdir -p "$PREFIX_DIR/bin"
  printf 'not ours\n' > "$PREFIX_DIR/bin/someone-elses-tool"

  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/uninstall.sh"
  assert_success

  assert_file_not_exist "$PREFIX_DIR/bin/plan"
  assert_file_not_exist "$PREFIX_DIR/libexec/plan-xp/plan-lint"
  assert_file_not_exist "$PREFIX_DIR/lib/plan-xp/core.sh"
  assert_file_not_exist "$PREFIX_DIR/share/plan-xp/schema/plan-lane.schema.json"
  assert_file_not_exist "$PREFIX_DIR/share/bash-completion/completions/plan"
  assert_file_exist "$PREFIX_DIR/bin/someone-elses-tool"
}

@test "uninstall: a dry run removes nothing" {
  env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh" > /dev/null 2>&1

  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/uninstall.sh" --dry-run
  assert_success
  assert_output --partial 'would remove'
  assert_file_executable "$PREFIX_DIR/bin/plan"
}

@test "uninstall: with no manifest it succeeds and says so" {
  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/uninstall.sh"
  assert_success
  assert_output --partial 'nothing to uninstall'
}

@test "install: refuses to clobber a foreign file without --force" {
  mkdir -p "$PREFIX_DIR/bin"
  printf 'not ours\n' > "$PREFIX_DIR/bin/plan"

  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh"
  assert_failure
  assert_output --partial 're-run with --force'
  assert_equal "$(cat "$PREFIX_DIR/bin/plan")" 'not ours'
}

@test "install: --force overwrites a foreign file" {
  mkdir -p "$PREFIX_DIR/bin"
  printf 'not ours\n' > "$PREFIX_DIR/bin/plan"

  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh" --force
  assert_success
  assert_file_executable "$PREFIX_DIR/bin/plan"
  refute_output --partial 'not ours'
}

# The guard has to cover every destination in a shared directory, not just the
# command. Guarding `bin/plan` alone while writing three such paths is an ownership
# claim the installer cannot keep: a prefix holding someone else's plan,
# completion, or man page would pass the guard and be overwritten regardless.
@test "install: refuses to clobber a foreign plan" {
  mkdir -p "$PREFIX_DIR/bin"
  printf 'not ours\n' > "$PREFIX_DIR/bin/plan"

  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh"
  assert_failure
  assert_output --partial 're-run with --force'
  assert_equal "$(cat "$PREFIX_DIR/bin/plan")" 'not ours'
  # Nothing else was written either: a refused install leaves no half-install
  # behind for the next run to trip over.
  assert_file_not_exist "$PREFIX_DIR/libexec/plan-xp/plan-lint"
}

@test "install: refuses to clobber a foreign completion" {
  mkdir -p "$PREFIX_DIR/share/bash-completion/completions"
  printf 'not ours\n' > "$PREFIX_DIR/share/bash-completion/completions/plan"

  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh"
  assert_failure
  assert_output --partial 're-run with --force'
  assert_equal \
    "$(cat "$PREFIX_DIR/share/bash-completion/completions/plan")" 'not ours'
}

@test "install: refuses to clobber a foreign man page" {
  mkdir -p "$PREFIX_DIR/share/man/man1"
  printf 'not ours\n' > "$PREFIX_DIR/share/man/man1/plan.1"

  run env DESTDIR="$STAGE" PREFIX=/usr/local "$PROJECT_DIR/install.sh"
  assert_failure
  assert_output --partial 're-run with --force'
  assert_equal "$(cat "$PREFIX_DIR/share/man/man1/plan.1")" 'not ours'
}

# The manifest is the uninstall's only authority, so an entry it did not install
# is a path it must not name. The man page is the one conditional destination:
# with no built page and no scdoc, nothing is written there, and recording it
# anyway would make a later uninstall delete a stranger's plan.1.
#
# The converse is the failure this gate exists for. A destination added to
# `plan_xp::install_files` and not to `plan_xp::write_manifest` installs a file
# that no uninstall will ever remove, and the install reports success. Reading
# the manifest back against the tree it just wrote is what turns "the two
# functions agree" from a convention into a property: every shared destination
# on disk is named, and every name resolves to something that exists.
@test "install: the manifest names every shared path the install wrote" {
  local stage="$BATS_TEST_TMPDIR/stage"
  mkdir -p "$stage"

  run env DESTDIR="$stage" PREFIX=/usr/local "$PROJECT_DIR/install.sh"
  assert_success

  local manifest="$stage/usr/local/share/plan-xp/install-manifest.txt"
  assert_file_exist "$manifest"

  # Every entry resolves. An entry naming nothing means the manifest records a
  # path the install did not write, which is how an uninstall reaches a file
  # this project never owned.
  local entry
  while IFS= read -r entry; do
    [ -n "$entry" ] || continue
    assert_exist "$stage$entry"
  done <"$manifest"

  # Every file installed outside the directories this project owns whole is
  # named. Those directories hold other projects' files, so an unrecorded one is
  # a leak that survives every uninstall.
  #
  # The files are discovered from the tree the install just wrote, not listed
  # here. A list would name the destinations it was written with and go on
  # passing when a new one is added to `plan_xp::install_files` and missed by
  # `plan_xp::write_manifest` — the exact regression this case exists to catch.
  # The stage began empty, so everything under it is something this install put
  # there.
  local path rel found=0
  while IFS= read -r path; do
    rel="${path#"$stage"}"
    case "$rel" in
      # The three directories namespaced by the project name. uninstall.sh
      # removes each whole, so the manifest names the directory and not the
      # files inside it.
      /usr/local/lib/plan-xp/* | /usr/local/libexec/plan-xp/* | /usr/local/share/plan-xp/*) continue ;;
    esac
    found=$((found + 1))
    grep -Fxq "$rel" "$manifest" ||
      fail "installed $rel but the manifest does not name it"
  done < <(find "$stage" -type f)

  # A discovery that selects nothing passes for the wrong reason. Three shared
  # destinations are installed unconditionally on a stage with scdoc available:
  # the command, the man page, and the completion. Everything else lands under a
  # directory this project owns whole.
  [ "$found" -ge 3 ] ||
    fail "found only $found shared file(s) under the stage; the discovery is wrong"
}

# XDG_DATA_HOME is a data root, not a prefix, and its default of
# $HOME/.local/share is one level below the prefix a user install wants. Reading
# it as the prefix is silent: it succeeds, and it puts the command somewhere no
# shell profile adds to PATH. The decoy value is what makes the two readings
# distinguishable, so an install that resolves the prefix from the wrong variable
# lands in the decoy and fails here.
#
# This is the one case that runs with both PREFIX and DESTDIR empty, so the
# installer resolves the prefix itself — and it resolves it from `id -u`, which
# selects /usr/local for root. A suite run as root would therefore install to the
# host rather than to the fixture. The shim pins the answer instead: the case
# exercises the non-root branch under every uid, and no write leaves the test's
# own temporary directory.
@test "install: a user install ignores XDG_DATA_HOME when choosing the prefix" {
  local home="$BATS_TEST_TMPDIR/home"
  mkdir -p "$home"

  local shim="$BATS_TEST_TMPDIR/shim" real_id
  real_id="$(command -v id)"
  mkdir -p "$shim"
  cat > "$shim/id" << SHIM
#!/usr/bin/env bash
# Only the uid question is answered here; every other use of \`id\` is the real
# one, so the shim cannot change behaviour it was not written to pin.
if [ "\${1:-}" = -u ] && [ "\$#" -eq 1 ]; then
  printf '1000\n'
  exit 0
fi
exec "$real_id" "\$@"
SHIM
  chmod +x "$shim/id"

  run env PATH="$shim:$PATH" HOME="$home" XDG_DATA_HOME="$home/decoy" \
    PREFIX= DESTDIR= "$PROJECT_DIR/install.sh"
  assert_success

  assert_file_executable "$home/.local/bin/plan"
  assert_file_exist "$home/.local/share/plan-xp/VERSION"
  assert_file_exist "$home/.local/share/man/man1/plan.1"
  assert_file_exist "$home/.local/share/bash-completion/completions/plan"
  assert_dir_not_exist "$home/decoy"
}

@test "uninstall: a man page the install never wrote is never removed" {
  local src="$BATS_TEST_TMPDIR/src"
  source_copy "$src"
  rm -f "$src/man/plan.1"

  run env PATH="$(path_without scdoc)" DESTDIR="$STAGE" PREFIX=/usr/local \
    "$src/install.sh"
  assert_success
  assert_output --partial 'the man page was not installed'
  assert_file_not_exist "$PREFIX_DIR/share/man/man1/plan.1"

  run grep -F 'man1/plan.1' "$PREFIX_DIR/share/plan-xp/install-manifest.txt"
  assert_failure

  # Someone else's page arrives afterwards; the uninstall must leave it alone.
  mkdir -p "$PREFIX_DIR/share/man/man1"
  printf 'not ours\n' > "$PREFIX_DIR/share/man/man1/plan.1"

  run env DESTDIR="$STAGE" PREFIX=/usr/local "$src/uninstall.sh"
  assert_success
  assert_file_exist "$PREFIX_DIR/share/man/man1/plan.1"
  assert_equal "$(cat "$PREFIX_DIR/share/man/man1/plan.1")" 'not ours'
}

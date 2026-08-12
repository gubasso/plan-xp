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
  assert_file_executable "$PREFIX_DIR/bin/check-plan"
  assert_file_exist "$PREFIX_DIR/lib/plan-xp/core.sh"
  assert_file_exist "$PREFIX_DIR/lib/plan-xp/loader.sh"
  assert_file_exist "$PREFIX_DIR/lib/plan-xp/helpers.sh"
  assert_file_exist "$PREFIX_DIR/libexec/plan-xp/commands/cmd_help.sh"
  assert_file_exist "$PREFIX_DIR/libexec/plan-xp/commands/cmd_version.sh"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/VERSION"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/schema/plan-lane.schema.json"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/schema/plan-config.schema.json"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/init/config.yml"
  assert_file_exist "$PREFIX_DIR/share/plan-xp/example/docs/plan/config.yml"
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

  run "$PREFIX_DIR/bin/check-plan" "$PREFIX_DIR/share/plan-xp/example/docs/plan"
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
  assert_file_not_exist "$PREFIX_DIR/bin/check-plan"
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

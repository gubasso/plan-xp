#!/usr/bin/env bats
# The command surface this build actually ships, and the boundary it must not
# pretend across.

setup() {
  load 'test_helper/common-setup'
  _common_setup
}

@test "cli: bare invocation prints help and succeeds" {
  run "$PLAN"
  assert_success
  assert_output --partial 'usage:'
}

@test "plan_cli::help_matches_build: help lists exactly the verbs this build carries" {
  run "$PLAN" help
  assert_success
  assert_output --partial 'commands in this build:'

  # Compare the shipped block against the loader's own answer rather than
  # against fixed line numbers: the point is that help cannot disagree with the
  # filesystem, and a positional assertion would break on any wording change.
  local listed expected
  listed="$("$PLAN" help |
    awk '/^commands in this build:/ { grab = 1; next } grab && /^$/ { exit } grab { print $1 }')"
  # The loader derives the list from the filesystem, so the expectation is the
  # filesystem too. A hand-written list here would have to be edited by every
  # story that adds a verb, and would pass until someone remembered.
  expected="$(cd "$PROJECT_DIR/libexec/commands" && ls cmd_*.sh |
    sed 's/^cmd_//; s/\.sh$//' | sort)"
  assert_equal "$listed" "$expected"
}

# The failure this guards against is a help text that advertises a verb the
# binary does not carry, which reads to a user as a broken install.
#
# What is asserted is dispatch, not success. A verb succeeding with no arguments
# was only ever true of `help` and `version`; `init` with no plan directory and no
# terminal is a usage error, and that is correct behaviour rather than a missing
# verb. So the assertion is that the loader resolved the name.
@test "cli: every verb listed as shipped is actually dispatchable" {
  run bash -c "\"$PLAN\" help |
    awk '/^commands in this build:/ { grab = 1; next }
         grab && /^\$/ { exit }
         grab { print \$1 }'"
  assert_success
  [ -n "$output" ]

  local verb
  while IFS= read -r verb; do
    run bash -c "'$PLAN' '$verb' < /dev/null"
    refute_output --partial "unknown command '$verb'"
    refute_output --partial 'defines no plan::cmd::'
  done <<< "$output"
}

@test "cli: unimplemented verbs are named under their own heading, never as available" {
  run "$PLAN" help
  assert_success
  assert_output --partial 'not implemented in this build:'

  # Each of these must appear only after the boundary line, never in the shipped
  # list above it.
  local shipped_block
  shipped_block="$("$PLAN" help |
    awk '/^commands in this build:/ { grab = 1; next } grab && /^$/ { exit } grab { print $1 }')"
  local verb
  for verb in board graph velocity flow epics dashboard doctor; do
    refute [ "$(printf '%s\n' "$shipped_block" | grep -Fx "$verb")" = "$verb" ]
  done
}

@test "cli: an unknown verb exits 2" {
  run "$PLAN" nosuchverb
  assert_failure 2
  assert_output --partial 'unknown command'
}

@test "cli: an unknown global option exits 2" {
  run "$PLAN" --nosuchflag
  assert_failure 2
  assert_output --partial 'unknown option'
}

@test "cli: version prints the VERSION file and nothing else" {
  run "$PLAN" version
  assert_success
  assert_output "$(tr -d '[:space:]' < "$PROJECT_DIR/VERSION")"
}

@test "cli: --version and version agree" {
  run "$PLAN" --version
  assert_success
  assert_output "$(tr -d '[:space:]' < "$PROJECT_DIR/VERSION")"
}

@test "cli: version rejects arguments" {
  run "$PLAN" version extra
  assert_failure 2
}

@test "cli: --help and help agree" {
  run "$PLAN" --help
  assert_success
  assert_output --partial 'commands in this build:'
}

@test "cli: the checks with no argument exit 2 and print usage" {
  run check
  assert_failure 2
  assert_output --partial 'usage: plan-lint'
}

@test "cli: the checks reject an unknown option" {
  run check --nosuchflag "$FIXTURE/docs/plan"
  assert_failure 2
  assert_output --partial 'unknown option'
}

@test "cli: the checks --help exits 0" {
  run check --help
  assert_success
  assert_output --partial 'usage: plan-lint'
}

# The checks are internal, so the one thing a caller may rely on is that they are
# not on PATH. bin/ holding one file is what ADR-0008 buys and what this asserts.
# Asked of git rather than of the directory: a stray untracked file is somebody's
# scratch, and what ADR-0008 claims is that this project ships one command.
@test "plan_cli::one_command: bin/ carries exactly one file" {
  run git -C "$PROJECT_DIR" ls-files bin/
  assert_success
  assert_output 'bin/plan'
}

# Run without the library bound, which is what a direct invocation looks like.
# It fails rather than resolving a layout of its own, because a second layout
# resolution is a second place the two layouts are described.
@test "plan_cli::linter_is_not_standalone: the checks refuse to run unbound" {
  run env -u PLAN_XP_LIB_DIR "$LINT" "$FIXTURE/docs/plan"
  assert_failure 2
  assert_output --partial 'run by plan, not directly'
}

@test "cli: a missing lane directory is reported rather than passing vacuously" {
  run check "$BATS_TEST_TMPDIR/nowhere"
  assert_failure
  assert_output --partial 'lane directory not found'
}

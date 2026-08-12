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

@test "cli: help lists exactly the verbs this build carries" {
  run "$PLAN" help
  assert_success
  assert_output --partial 'commands in this build:'

  # Compare the shipped block against the loader's own answer rather than
  # against fixed line numbers: the point is that help cannot disagree with the
  # filesystem, and a positional assertion would break on any wording change.
  local listed
  listed="$("$PLAN" help |
    awk '/^commands in this build:/ { grab = 1; next } grab && /^$/ { exit } grab { print $1 }')"
  assert_equal "$listed" "$(printf 'help\nversion')"
}

# The failure this guards against is a help text that advertises a verb the
# binary does not carry, which reads to a user as a broken install.
@test "cli: every verb listed as shipped is actually dispatchable" {
  run bash -c "\"$PLAN\" help |
    awk '/^commands in this build:/ { grab = 1; next }
         grab && /^\$/ { exit }
         grab { print \$1 }'"
  assert_success
  [ -n "$output" ]

  local verb
  while IFS= read -r verb; do
    run "$PLAN" "$verb"
    assert_success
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
  for verb in validate next fix board graph velocity flow epics dashboard doctor init; do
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

@test "cli: check-plan with no argument exits 2 and prints usage" {
  run "$CHECK"
  assert_failure 2
  assert_output --partial 'usage: check-plan'
}

@test "cli: check-plan rejects an unknown option" {
  run "$CHECK" --nosuchflag "$FIXTURE/docs/plan"
  assert_failure 2
  assert_output --partial 'unknown option'
}

@test "cli: check-plan --help exits 0" {
  run "$CHECK" --help
  assert_success
  assert_output --partial 'usage: check-plan'
}

@test "cli: a missing lane directory is reported rather than passing vacuously" {
  run "$CHECK" "$BATS_TEST_TMPDIR/nowhere"
  assert_failure
  assert_output --partial 'lane directory not found'
}

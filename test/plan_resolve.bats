#!/usr/bin/env bats
# Where a verb finds the zone. One resolution serves every verb that reads the
# record, so these cases drive it through whichever verb shows the answer most
# plainly rather than repeating themselves per verb.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  ZONE="$(copy_fixture host)"
  ROOT="$(project_of "$ZONE")"
  export ZONE ROOT
}

@test "plan_resolve::walks_up: a verb run from a nested directory finds the zone" {
  mkdir -p "$ROOT/src/parser"

  run bash -c "cd '$ROOT/src/parser' && '$PLAN' next"
  assert_success
  assert_output '004  Profile Composition  2pt  docs/plan/stories/004-profile-composition.md'
}

# The argument is where the walk starts, so it reaches a zone the working
# directory would never have found, and the working directory does not colour
# the answer.
@test "plan_resolve::argument_overrides: the named directory wins over the cwd" {
  local other="$BATS_TEST_TMPDIR/other"
  cp -R "$FIXTURE" "$other"
  sed -i '1s/.*/# 004 — The Other Project/' \
    "$other/docs/plan/stories/004-profile-composition.md"

  run bash -c "cd '$ROOT' && '$PLAN' next '$other/docs/plan'"
  assert_success
  assert_output --partial 'The Other Project'
}

# Naming a directory that is not the zone still resolves, because the walk starts
# there and the config says where the zone is. One mechanism, not two.
@test "plan_resolve::argument_need_not_be_the_zone_itself" {
  run "$PLAN" next "$ROOT"
  assert_success
  assert_output --partial '004  Profile Composition'
}

@test "plan_resolve::no_config_is_usage_error: outside a project a verb exits 2" {
  local nowhere="$BATS_TEST_TMPDIR/nowhere"
  mkdir -p "$nowhere"

  run "$PLAN" next "$nowhere"
  assert_failure 2
  # The diagnostic names where the walk began. Told only that nothing was found,
  # a reader cannot tell a missing config from a walk that started somewhere
  # they did not expect.
  assert_output --partial "no .plan-xp.yml found from $nowhere upward"
}

@test "plan_resolve::foreign_zone: the worked example is reachable by naming it" {
  run bash -c "cd '$PROJECT_DIR' && '$PLAN' validate share/example/docs/plan"
  assert_success
  assert_line 'ok: 6 stories, 1 epic, 1 open question'
}

# The two codes answer different questions, and flattening them would make a
# caller retry an invocation that will never succeed. A record that fails a check
# was found and judged; a missing config was never found at all.
@test "plan_resolve::failure_is_not_usage: a rejected record still exits 1" {
  sed -i 's/^lane: todo$/lane: nonsense/' "$ZONE/lanes/todo.yml"

  run "$PLAN" validate "$ZONE"
  assert_failure 1
}

# init resolves nothing: it writes, and a walk there would let a scaffold land in
# a parent project by surprise. The check is that a run inside a project that
# already has a zone still refuses to invent a plan directory.
@test "plan_resolve::init_does_not_discover: the writer is not a caller of the walk" {
  run bash -c "cd '$ROOT' && '$PLAN' init < /dev/null"
  assert_failure 2
  assert_output --partial 'no plan directory given'
}

# The positional is the only argument a reading verb takes. An option arriving
# where the directory goes is a wrong invocation, and reporting it as a missing
# directory would send the reader looking for a path they never meant to pass.
@test "plan_resolve::rejects_an_option_in_the_positional" {
  run "$PLAN" next --nosuchflag
  assert_failure 2
  assert_output --partial 'not an option'
}

#!/usr/bin/env bats
# `plan validate`: the linter's verdict and the schema half, through one verb.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  ZONE="$(copy_fixture host)"
  export ZONE
}

@test "plan_validate::reports_a_census: a coherent record is counted, not merely accepted" {
  run "$PLAN" validate "$ZONE"
  assert_success
  # Singular and plural both appear, because a census reading "1 epics" is a
  # sentence nobody wrote on purpose.
  assert_line 'ok: 6 stories, 1 epic, 1 open question'
}

@test "plan_validate::propagates_failure: a record the linter rejects exits 1" {
  sed -i 's/^lane: todo$/lane: nonsense/' "$ZONE/lanes/todo.yml"

  run "$PLAN" validate "$ZONE"
  assert_failure 1
  assert_output --partial "lane: 'nonsense' does not match the file name 'todo'"
  refute_output --partial 'ok:'
}

# The schema half is optional because its runner is. A skipped check that
# reported nothing would be indistinguishable from one that passed, which is the
# whole failure mode this line exists to rule out.
@test "plan_validate::reports_missing_checker: an absent check-jsonschema is named" {
  run env PATH="$(path_without check-jsonschema)" "$PLAN" validate "$ZONE"
  assert_success
  assert_line 'schemas: skipped — check-jsonschema not on PATH'
}

@test "plan_validate::runs_the_schema_half_when_it_can" {
  run "$PLAN" validate "$ZONE"
  assert_success
  assert_line 'schemas: ok'
}

# The runner is optional; the schemas it reads are not. They ship beside the
# program, so their absence is a broken installation, and reporting it as a
# skipped check would hand a reader a green line for a half that cannot run.
@test "plan_validate::missing_schemas_are_not_a_skip" {
  local root="$BATS_TEST_TMPDIR/no-schemas"
  mkdir -p "$root/bin" "$root/share"
  cp "$PROJECT_DIR/bin/plan" "$PROJECT_DIR/bin/check-plan" "$root/bin/"
  ln -s "$PROJECT_DIR/lib" "$root/lib"
  ln -s "$PROJECT_DIR/libexec" "$root/libexec"

  run "$root/bin/plan" validate "$ZONE"
  assert_failure 1
  assert_output --partial "no schemas at $root/share/schema"
  refute_output --partial 'ok:'
}

# The two halves fail independently. A lane file the schema rejects and the
# linter accepts must still fail the verb, or the split would let a defect
# through whichever half did not look for it.
@test "plan_validate::propagates_a_schema_failure" {
  write_summary "$ZONE/lanes/todo.yml" "$(head_chars 12)"

  run "$CHECK" "$ZONE"
  assert_success

  run "$PLAN" validate "$ZONE"
  assert_failure 1
}

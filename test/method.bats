#!/usr/bin/env bats
# The method document that ships into an adopting project.
#
# `share/init/` is excluded from dprint and from the general markdownlint hook,
# because it is a payload copied verbatim into somebody else's repository. So it
# carries no inherited gate at all, and everything that must be true of it is
# asserted here. A defect in this file fails a project that is not this one, and
# cannot be swept from here once it has shipped.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  METHOD="$PROJECT_DIR/share/init/AGENTS.md"
  HOST="$BATS_TEST_TMPDIR/host"
  mkdir -p "$HOST"
  export METHOD HOST
}

init() { # init <args...>
  "$PLAN" init --root "$HOST" --iteration-start 2026-08-17 --plan-dir docs/plan "$@"
}

@test "method::no_placeholder_survives: nothing angle-bracketed reaches the emitted zone" {
  # Each placeholder is asserted on its own. An either-or would pass with one of
  # them already hard-coded, which is exactly the drift this guards against: a
  # command name written into the payload cannot be swept once it has shipped.
  local placeholder
  for placeholder in '<GATE_VALIDATE>' '<GATE_FIX>'; do
    run grep -F "$placeholder" "$METHOD"
    assert_success
  done

  init
  run grep -n '<[A-Z_]\+>' "$HOST/docs/plan/AGENTS.md"
  assert_failure
}

@test "method::the_gate_it_names_is_the_gate_this_build_ships" {
  init
  # Validation is a verb and the repair is still the sibling program, so the
  # emitted document names one of each. When the repair becomes a verb the
  # substitution changes and this document changes with it, which is the whole
  # reason the placeholder exists.
  run grep -F 'plan validate docs/plan' "$HOST/docs/plan/AGENTS.md"
  assert_success
  run grep -F 'plan fix docs/plan' "$HOST/docs/plan/AGENTS.md"
  assert_success
}

@test "method::zone_still_validates: a zone carrying the document passes the linter" {
  init
  assert_file_exist "$HOST/docs/plan/AGENTS.md"

  run check "$HOST/docs/plan"
  assert_success
}

# Every relative link would resolve into the host's tree and point at nothing,
# because none of the documents it could name is copied there.
@test "method::links_are_absolute_or_absent: the payload carries no relative link" {
  local file
  while IFS= read -r file; do
    run grep -nE '\]\((\.|[^)]*\.md)' "$file"
    assert_failure
  done < <(find "$PROJECT_DIR/share/init" -type f -name '*.md')
}

# The tree teaches nothing the filesystem does not already own, and an index of it
# in a document is a second copy that drifts the moment a directory is added.
@test "method::teaches_no_filesystem_index" {
  run grep -nE '^\s*(stories/|lanes/|epics/)\s*$' "$METHOD"
  assert_failure
}

@test "plan_init::keeps_an_existing_method_document: an existing one is reported and left alone" {
  mkdir -p "$HOST/docs/plan"
  printf '# Our own method\n\nWritten by us.\n' > "$HOST/docs/plan/AGENTS.md"
  local before
  before="$(md5sum < "$HOST/docs/plan/AGENTS.md")"

  run init
  assert_success
  assert_output --partial 'exists  docs/plan/AGENTS.md'

  assert_equal "$(md5sum < "$HOST/docs/plan/AGENTS.md")" "$before"
}

# The epic loop the method teaches. A defect here fails a project that is not
# this one, and cannot be swept from here once it has shipped.
@test "method::teaches_both_halves_of_the_epic_loop" {
  init
  local doc="$HOST/docs/plan/AGENTS.md"

  # Planning: the epic and its stories are the plan.
  run grep -F 'Planning with an epic' "$doc"
  assert_success
  # Executing: name the epic, take one, ask again.
  run grep -F 'Executing an epic' "$doc"
  assert_success
  run grep -F 'ask again' "$doc"
  assert_success
}

@test "method::the_epic_verb_it_names_is_the_verb_this_build_ships" {
  init
  local doc="$HOST/docs/plan/AGENTS.md"

  run grep -F 'plan epic <epic-id> docs/plan' "$doc"
  assert_success
  run grep -F 'plan epic <epic-id> --json docs/plan' "$doc"
  assert_success
  run grep -F 'plan epic <epic-id> --write docs/plan' "$doc"
  assert_success
}

# The boundary ADR-0005 draws. A reader must not come away thinking an epic
# sequences its members, because the whole ranking discipline rests on it not.
@test "method::does_not_teach_an_epic_as_a_sequence" {
  init
  local doc="$HOST/docs/plan/AGENTS.md"

  run grep -F 'no member list' "$doc"
  assert_success
  run grep -F 'no ordering' "$doc"
  assert_success
  # And it says what the answer is not, which is the half a reader skips.
  run grep -F 'not: a schedule' "$doc"
  assert_success
}

# The cache is described where a reader might otherwise trust the file over the
# record, which is the one way that file can mislead.
@test "method::names_the_cache_as_a_cache" {
  init
  run grep -F 'the record is the authority' "$HOST/docs/plan/AGENTS.md"
  assert_success
}

# A substitution value carrying any character at all. Every sed delimiter is a
# character a shell command can contain, and a `#` in the emitted line is what
# turned that from a hazard into a failure.
@test "method::substitution_survives_a_value_carrying_punctuation" {
  init
  local doc="$HOST/docs/plan/AGENTS.md"

  run grep -F '# parse it' "$doc"
  assert_success
  run grep -n '<GATE' "$doc"
  assert_failure
}

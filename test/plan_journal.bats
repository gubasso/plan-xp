#!/usr/bin/env bats
# The transition journal, as the linter reads it.
#
# The journal and the lane files are two halves of one record, not two stores,
# and the check holding them in agreement is the reason that sentence is true.
# Each case here writes the journal it wants and asserts what the gate must
# therefore say — including which class it says it in, since a failure and a
# warning differ in exactly what they do to an exit code.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  ZONE="$(copy_fixture journal)"
  mkdir -p "$ZONE/journal"
  export ZONE
}

# One journal, from lines given as `<at> <from> <to>`, tabs supplied here so a
# case never has to spell one and no editor can eat it.
journal() { # journal <id> <"at from to">...
  local id="$1" line
  shift
  : > "$ZONE/journal/$id.tsv"
  for line in "$@"; do
    # shellcheck disable=SC2086  # deliberate split into the three fields
    set -- $line
    printf '%s\t%s\t%s\n' "$1" "$2" "$3" >> "$ZONE/journal/$id.tsv"
  done
}

@test "plan_journal::absent_is_legal: an entry with no journal is accepted" {
  # The fixture has no journal directory content at all. An entry that never
  # moved has no file, and that is the honest representation rather than a gap.
  rmdir "$ZONE/journal"
  run check "$ZONE"
  assert_success
}

@test "plan_journal::accepts_canonical: a well-formed journal validates" {
  journal 004 '2026-08-13T09:00:00Z todo doing'
  run check "$ZONE"
  assert_success
  refute_output --partial 'journal'
}

@test "plan_journal::malformed_line: a line that is not three fields fails, named" {
  printf 'nope\n' > "$ZONE/journal/004.tsv"
  run check "$ZONE"
  assert_failure
  assert_output --partial 'journal/004.tsv:1'
  assert_output --partial 'not three tab-separated fields'
  # The raw text reaches the reader, who otherwise has to open the file to see
  # which of several plausible mistakes they made.
  assert_output --partial 'nope'
}

@test "plan_journal::unknown_lane: a lane outside the five fails" {
  journal 004 '2026-08-13T09:00:00Z todo progress'
  run check "$ZONE"
  assert_failure
  assert_output --partial "unknown lane 'progress'"
}

@test "plan_journal::timestamp_form: an instant not in the canonical form fails" {
  local form
  # Each of these is a real timestamp and none is the one form. Lexical order is
  # chronological order only while every instant is written the same way, which
  # is what the monotonicity check below rests on.
  for form in '2026-08-13 09:00:00' '2026-08-13T09:00:00+02:00' '2026-08-13T09:00Z'; do
    journal 004 "$form todo doing"
    run check "$ZONE"
    assert_failure
    assert_output --partial 'is not RFC 3339 UTC'
  done
}

@test "plan_journal::timestamp_values: an instant shaped right but naming no moment fails" {
  local form
  # Each of these has the canonical shape and names a moment no clock produced.
  # Shape alone would take all of them, and the record would then be ordered by
  # a date that never happened — lexically, so the wrong order would look right.
  for form in '2026-13-01T09:00:00Z' '2026-00-01T09:00:00Z' '2026-08-32T09:00:00Z' \
    '2026-08-00T09:00:00Z' '2026-02-30T09:00:00Z' '2025-02-29T09:00:00Z' \
    '2026-08-13T24:00:00Z' '2026-08-13T09:60:00Z' '2026-08-13T09:00:61Z'; do
    journal 004 "$form todo doing"
    run check "$ZONE"
    assert_failure
    assert_output --partial "timestamp '$form' is not RFC 3339"
  done
}

@test "plan_journal::timestamp_edges: the moments a range check must still admit" {
  local form
  # A leap day, a leap second, and the two ends of a day. Rejecting any of these
  # would turn a correct clock's output into a gate failure.
  for form in '2024-02-29T00:00:00Z' '2026-06-30T23:59:60Z' '2026-08-13T23:59:59Z'; do
    journal 004 "$form todo doing"
    run check "$ZONE"
    assert_success
  done
}

@test "plan_journal::monotonic: an out-of-order event warns and does not gate" {
  # The last event names the lane 004 sits in, so the only thing this journal is
  # wrong about is the order — which is what makes the case about the order.
  journal 004 '2026-08-13T09:00:00Z review doing' '2026-08-12T09:00:00Z review doing'
  run check "$ZONE"
  # A person repairs this by reading two adjacent lines, and nothing downstream
  # breaks meanwhile, so it never reaches an exit code.
  assert_output --partial 'warning: event precedes the event above it'
  assert_output --partial 'journal/004.tsv:2'
  assert_success
}

@test "plan_journal::not_in_the_future: an event dated after now fails" {
  journal 004 '2099-01-01T00:00:00Z todo doing'
  run check "$ZONE"
  assert_failure
  assert_output --partial 'dated after now'
}

@test "plan_journal::orphan: a journal whose id sits in no lane fails" {
  journal 777 '2026-08-13T09:00:00Z todo doing'
  run check "$ZONE"
  assert_failure
  assert_output --partial 'journal for 777, which is in no lane'
}

@test "plan_journal::lane_disagreement_fails: a last event naming another lane is a failure" {
  # 004 sits in doing in the fixture. This journal says it ended in review.
  journal 004 '2026-08-11T09:00:00Z todo doing' '2026-08-12T10:00:00Z doing review'
  run check "$ZONE"
  assert_failure
  assert_output --partial "last event says 'review' but 004 sits in doing.yml"
  # The tool cannot know which side is the truth, so it offers both repairs
  # rather than picking one and being wrong half the time.
  assert_output --partial 'either move the entry to review'
  assert_output --partial 'append the event'
}

# The grandfathering rule, which is what lets this project's own closed entries
# and every already-adopted record survive the commit that turned the gate on.
# An entry with a journal is held to it, an entry without one is not, and there
# is nothing in between.
@test "plan_journal::grandfathered: an entry with no journal is held to nothing" {
  journal 004 '2026-08-11T09:00:00Z todo doing'
  run check "$ZONE"
  assert_success

  # Every other entry in the fixture has no journal, and the gate that just
  # judged 004 says nothing about any of them.
  refute_output --partial '006'
  refute_output --partial '009'
}

@test "plan_journal::closed_entry_last_event_names_closed" {
  # 002 is closed in the fixture. A journal that stops short of closed says the
  # entry is somewhere it is not.
  journal 002 '2026-08-11T09:00:00Z todo doing' '2026-08-12T10:00:00Z doing review'
  run check "$ZONE"
  assert_failure
  assert_output --partial "002 is in closed.yml but its last event says 'review'"
}

@test "plan_journal::closing_dates_agree: the closing event and the closed field name one day" {
  local field
  field="$(awk '/id: "002"/{grab=1} grab && /closed:/{gsub(/[^0-9-]/, ""); print; exit}' \
    "$ZONE/lanes/closed.yml")"

  journal 002 "${field}T09:00:00Z review closed"
  run check "$ZONE"
  assert_success

  # And a day apart is a record that cannot say when the entry closed.
  journal 002 '2026-01-01T09:00:00Z review closed'
  run check "$ZONE"
  assert_failure
  assert_output --partial 'the closing event is dated 2026-01-01'
  assert_output --partial "records closed: $field"
}

@test "plan_journal::lane_agreement_is_quiet: a last event naming the entry's lane says nothing" {
  journal 004 '2026-08-13T09:00:00Z todo doing'
  run check "$ZONE"
  assert_success
  refute_output --partial 'last event says'
}

@test "plan_journal::a_return_visit_is_two_lines_not_a_rewrite" {
  journal 004 \
    '2026-08-11T09:00:00Z todo doing' \
    '2026-08-12T10:00:00Z doing review' \
    '2026-08-12T16:00:00Z review doing'
  run check "$ZONE"
  assert_success
  # Three events, and the entry is back where it started. A scalar field could
  # not hold this, which is the whole reason the journal is a stream.
  assert_equal "$(wc -l < "$ZONE/journal/004.tsv")" 3
}

@test "plan_cli::no_new_dependency: the checks still need only the base runtime" {
  journal 004 '2026-08-13T09:00:00Z todo doing'

  # The journal format was chosen to be readable by awk and nothing else. If
  # this ever fails, the format acquired a parser and the budget was spent.
  local tool
  for tool in jq yq python3; do
    run env PATH="$(path_without "$tool")" \
      PLAN_XP_LIB_DIR="$PROJECT_DIR/lib" "$LINT" "$ZONE"
    assert_success
  done
}

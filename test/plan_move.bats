#!/usr/bin/env bats
# The verb that performs a lane transition.
#
# It writes three files, so the property that matters most is the one a reader
# cannot see in a passing run: a refused move writes nothing at all. Several
# cases here snapshot the whole zone and assert it came back unchanged, because
# a half-move is the failure this verb exists to make impossible.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  ZONE="$(copy_fixture move)"
  export ZONE
}

# Every byte of the zone, so a case can assert that a refused run changed none of
# them. Asserting on one file would miss a write to the other two.
snapshot() { # snapshot -> <digest>
  find "$ZONE" -type f -exec sha256sum {} + | sort -k2
}

move() { # move <args...>
  "$PLAN" move "$@" "$ZONE"
}

@test "plan_move::moves_and_records: a legal move relocates the block and appends one event" {
  run move 013 --to todo
  assert_success
  assert_output --partial 'lanes/backlog.yml'
  assert_output --partial 'lanes/todo.yml'
  assert_output --partial 'backlog -> todo'

  refute grep -q '013' "$ZONE/lanes/backlog.yml"
  run grep -c 'id: "013"' "$ZONE/lanes/todo.yml"
  assert_output 1

  assert_file_exist "$ZONE/journal/013.tsv"
  assert_equal "$(wc -l < "$ZONE/journal/013.tsv")" 1
  run cat "$ZONE/journal/013.tsv"
  assert_output --regexp '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z	backlog	todo$'
}

@test "plan_move::block_survives: the block travels byte-identical, comments and all" {
  # The fixture's 013 carries a note and a tags line. Re-serialising YAML would
  # lose or reorder them, and the reviewable diff is the whole point.
  local before after
  before="$(awk '/id: "013"/{grab=1} grab && /^[[:space:]]*-[[:space:]]+id:/ && !/013/{exit} grab' \
    "$ZONE/lanes/backlog.yml")"

  move 013 --to todo > /dev/null

  after="$(awk '/id: "013"/{grab=1} grab && /^[[:space:]]*-[[:space:]]+id:/ && !/013/{exit} grab' \
    "$ZONE/lanes/todo.yml")"
  assert_equal "$before" "$after"
  assert_regex "$after" 'note:'
  assert_regex "$after" 'tags:'
}

@test "plan_move::preflight_writes_nothing: a failed check leaves every file untouched" {
  local before
  before="$(snapshot)"

  # An ineligible destination, which is a check rather than a bad invocation.
  run move 009 --to doing
  assert_failure 1

  assert_equal "$(snapshot)" "$before"
  assert_file_not_exist "$ZONE/journal/009.tsv"
}

@test "plan_move::ineligible_destination: an open dependency exits 1 and names it" {
  run move 009 --to doing
  assert_failure 1
  assert_output --partial '009 needs 006'
  assert_output --partial 'not closed'
}

@test "plan_move::blocked_by_question: an open question blocking the entry exits 1" {
  # 006 has no unclosed dependency, so the question is the only thing that can
  # stop it — which is what makes this case about the question and not about a
  # dependency that happened to fire first.
  cat > "$ZONE/open-questions.md" << 'EOF'
# Open questions

## Q-001 — Undecided

Raised: 2026-01-01.
Blocks: 006 — the shape is not settled.
Exit: a decision record.
EOF

  run move 006 --to doing
  assert_failure 1
  assert_output --partial 'blocked by an open question'
}

@test "plan_move::close_requires_outcome: closing without an outcome exits 2" {
  run move 003 --to closed
  assert_failure 2
  assert_output --partial '--outcome'
  # And nothing was written on the way to refusing.
  refute grep -q '003' "$ZONE/lanes/closed.yml"
}

@test "plan_move::reshaped_requires_successor: reshaped without a successor exits 2" {
  run move 003 --to closed --outcome reshaped
  assert_failure 2
  assert_output --partial '--succeeded-by'
}

@test "plan_move::close_dates_agree: the closed field and the event carry the same date" {
  move 003 --to closed --outcome done > /dev/null

  local field event
  field="$(awk '/id: "003"/{grab=1} grab && /closed:/{gsub(/[^0-9-]/, ""); print; exit}' \
    "$ZONE/lanes/closed.yml")"
  event="$(awk -F'\t' 'END {print substr($1, 1, 10)}' "$ZONE/journal/003.tsv")"

  # One clock, read once. Two reads either side of midnight UTC would disagree,
  # and the disagreement would be invisible until someone measured a cycle time.
  assert_equal "$field" "$event"
}

@test "plan_move::leaves_a_valid_record: the record validates after every legal move" {
  local target
  # A move through every lane, each validated in turn, so a defect in one lane's
  # rewrite cannot hide behind another's. 013 waits on an open dependency, so it
  # travels the lanes that carry no eligibility rule.
  for target in todo backlog todo; do
    run check "$ZONE"
    assert_success
    run move 013 --to "$target"
    assert_success
  done
  run check "$ZONE"
  assert_success
}

@test "plan_move::dry_run_is_read_only: the report is printed and no file changes" {
  local before
  before="$(snapshot)"

  run move 013 --to todo --dry-run
  assert_success
  assert_output --partial 'backlog -> todo'
  assert_output --partial 'nothing was written'
  assert_equal "$(snapshot)" "$before"
}

@test "plan_move::already_there: moving into the occupied lane exits 2" {
  run move 013 --to backlog
  assert_failure 2
  assert_output --partial 'already in backlog'
}

@test "plan_move::an_emptied_lane_keeps_a_legal_shape" {
  # doing.yml holds one entry in the fixture. Emptying it must leave a lane file
  # the schema still accepts: `stories:` with nothing under it parses as null.
  move 004 --to review > /dev/null

  run grep -c 'stories: \[\]' "$ZONE/lanes/doing.yml"
  assert_output 1
  run schema_check "$ZONE/lanes/doing.yml"
  assert_success
}

@test "plan_move::an_empty_destination_becomes_a_sequence" {
  local zone_before
  zone_before="$(cat "$ZONE/lanes/backlog.yml")"
  assert_regex "$zone_before" 'stories:'

  # Move everything out of backlog and then back in: the destination has to turn
  # its empty flow sequence into a real one, or the entry lands unparsable.
  move 013 --to todo > /dev/null
  move 013 --to backlog > /dev/null

  run schema_check "$ZONE/lanes/backlog.yml"
  assert_success
  run check "$ZONE"
  assert_success
}

@test "plan_move::refuses_an_id_in_no_lane" {
  run move 777 --to todo
  assert_failure 2
  assert_output --partial '777 is in no lane'
}

@test "plan_move::refuses_a_lane_that_is_not_one" {
  run move 013 --to somewhere
  assert_failure 2
  assert_output --partial 'is not a lane'
}

@test "plan_move::refuses_to_choose_a_destination" {
  # No --to, no default, no next-lane promotion. The rule that lane membership
  # is a human decision is what this verb must not quietly cross.
  run move 013
  assert_failure 2
  assert_output --partial '--to'
}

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

@test "plan_move::a_successor_belongs_to_reshaped: done with a successor exits 2" {
  # The lane schema forbids the field unless the outcome is reshaped, so a run
  # that accepted it here would write an entry no schema runner would take.
  run move 003 --to closed --outcome done --succeeded-by 013
  assert_failure 2
  assert_output --partial '--succeeded-by belongs to --outcome reshaped'
  refute grep -q 'succeeded_by' "$ZONE/lanes/closed.yml"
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

# --- the transition commit ---
#
# Opt-in, and its absence is not a default. Every case here either configures the
# block or asserts what happens without it, because "commits nothing" is the
# behaviour a project that never opts in depends on.

git_zone() { # git_zone [<commit type> <scope>] -> <project root>
  local root="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$root"
  cp -R "$FIXTURE"/. "$root/"
  [ "$#" -eq 0 ] || printf 'commit:\n  type: %s\n  scope: %s\n' "$1" "$2" >> "$root/.plan-xp.yml"
  git -C "$root" init -q .
  git -C "$root" config user.email 'test@example.invalid'
  git -C "$root" config user.name 'Test'
  git -C "$root" add -A
  git -C "$root" commit -qm 'the record before any transition'
  printf '%s\n' "$root"
}

@test "plan_move_commit::absent_block_commits_nothing" {
  local root
  root="$(git_zone)"

  run "$PLAN" move 013 --to todo "$root/docs/plan"
  assert_success
  # The record was written and reported.
  assert_output --partial 'backlog -> todo'
  refute_output --partial 'committed'

  # And the history is untouched, which is what a project that never opts in
  # is relying on.
  assert_equal "$(git -C "$root" rev-list --count HEAD)" 1
  run git -C "$root" status --porcelain
  refute_output ''
}

@test "plan_move_commit::move_message_shape" {
  local root
  root="$(git_zone docs plan)"

  run "$PLAN" move 013 --to todo "$root/docs/plan"
  assert_success

  run git -C "$root" log -1 --pretty=%s
  # Every token comes from the transition or the entry. No body and no trailer:
  # a trailer restating the event would be a second store of the journal line.
  assert_output 'docs(plan): move 013 oauth-hardening from backlog to todo'
  run git -C "$root" log -1 --pretty=%b
  assert_output ''
}

@test "plan_move_commit::close_message_shape" {
  local root
  root="$(git_zone chore planning)"

  run "$PLAN" move 003 --to closed --outcome done "$root/docs/plan"
  assert_success

  run git -C "$root" log -1 --pretty=%s
  assert_output 'chore(planning): close 003 supervised-child-runtime as done'
}

@test "plan_move_commit::carries_exactly_the_paths_it_wrote" {
  local root
  root="$(git_zone docs plan)"

  # An unrelated edit, staged, that this transition did not write. It must not
  # ride along in a commit whose message describes only the transition.
  printf 'unrelated\n' > "$root/README.md"
  git -C "$root" add README.md

  "$PLAN" move 013 --to todo "$root/docs/plan" > /dev/null

  run git -C "$root" show --name-only --pretty=format: HEAD
  assert_output --partial 'docs/plan/lanes/backlog.yml'
  assert_output --partial 'docs/plan/lanes/todo.yml'
  assert_output --partial 'docs/plan/journal/013.tsv'
  refute_output --partial 'README.md'
}

@test "plan_move_commit::refuses_staged_changes_on_a_path_it_will_write" {
  local root before
  root="$(git_zone docs plan)"

  printf '\n# an edit nobody described\n' >> "$root/docs/plan/lanes/todo.yml"
  git -C "$root" add docs/plan/lanes/todo.yml
  before="$(git -C "$root" rev-parse HEAD)"

  run "$PLAN" move 013 --to todo "$root/docs/plan"
  assert_failure
  assert_output --partial 'already has staged changes'

  # Refused before the write, so the record is untouched too.
  assert_equal "$(git -C "$root" rev-parse HEAD)" "$before"
  assert_file_not_exist "$root/docs/plan/journal/013.tsv"
}

@test "plan_move_commit::refuses_unstaged_changes_on_a_path_it_will_write" {
  local root before
  root="$(git_zone docs plan)"

  # Unstaged rather than staged, and `git add <path>` records the whole file,
  # so this edit would land in the transition's commit without ever having been
  # staged by the person who made it.
  printf '\n# an edit nobody described\n' >> "$root/docs/plan/lanes/todo.yml"
  before="$(git -C "$root" rev-parse HEAD)"

  run "$PLAN" move 013 --to todo "$root/docs/plan"
  assert_failure
  assert_output --partial 'already has unstaged changes'

  assert_equal "$(git -C "$root" rev-parse HEAD)" "$before"
  assert_file_not_exist "$root/docs/plan/journal/013.tsv"
}

@test "plan_move_commit::refuses_a_merge_in_progress" {
  local root
  root="$(git_zone docs plan)"
  : > "$root/.git/MERGE_HEAD"

  run "$PLAN" move 013 --to todo "$root/docs/plan"
  assert_failure
  assert_output --partial 'MERGE_HEAD is in progress'
  assert_file_not_exist "$root/docs/plan/journal/013.tsv"
}

@test "plan_move_commit::refuses_a_block_outside_a_work_tree" {
  local root
  root="$BATS_TEST_TMPDIR/notrepo"
  mkdir -p "$root"
  cp -R "$FIXTURE"/. "$root/"
  printf 'commit:\n  type: docs\n  scope: plan\n' >> "$root/.plan-xp.yml"

  run "$PLAN" move 013 --to todo "$root/docs/plan"
  assert_failure
  assert_output --partial 'not a git work tree'
  assert_file_not_exist "$root/docs/plan/journal/013.tsv"
}

@test "plan_move_commit::no_commit_writes_the_record_and_stops" {
  local root
  root="$(git_zone docs plan)"

  run "$PLAN" move 013 --to todo --no-commit "$root/docs/plan"
  assert_success
  refute_output --partial 'committed'
  assert_equal "$(git -C "$root" rev-list --count HEAD)" 1
  # The record did change; only the commit was skipped.
  assert_file_exist "$root/docs/plan/journal/013.tsv"
}

@test "plan_move_commit::the_projects_own_hooks_run" {
  local root
  root="$(git_zone docs plan)"

  # A hook that refuses everything. There is no --no-verify, so this must stop
  # the commit — a generated message that passes only by skipping verification
  # is one that fails the first time a person writes it by hand.
  mkdir -p "$root/.git/hooks"
  printf '#!/bin/sh\nexit 1\n' > "$root/.git/hooks/pre-commit"
  chmod +x "$root/.git/hooks/pre-commit"

  run "$PLAN" move 013 --to todo "$root/docs/plan"
  assert_failure
  assert_output --partial 'the commit was refused'
  assert_equal "$(git -C "$root" rev-list --count HEAD)" 1
}

@test "plan_move_commit::a_half_configured_block_is_refused" {
  local root
  root="$BATS_TEST_TMPDIR/half"
  mkdir -p "$root"
  cp -R "$FIXTURE"/. "$root/"
  printf 'commit:\n  type: docs\n' >> "$root/.plan-xp.yml"

  run "$PLAN" move 013 --to todo "$root/docs/plan"
  assert_failure
  assert_output --partial 'needs both type and scope'
  # The schema says the same thing; saying it here means a project without a
  # schema runner is refused rather than given a message with an empty scope.
  assert_file_not_exist "$root/docs/plan/journal/013.tsv"
}

# The claim in the file header is that the whole transition happens or none of
# it does. The dangerous shape is a failure *between* two writes, which no
# preflight can rule out — so the writes are prepared whole and installed last,
# and this case drives the one failure that reaches that window.
@test "plan_move::a_failure_between_writes_leaves_the_record_whole" {
  local before
  # A journal path that is a regular file: mkdir fails, and it fails at the one
  # moment both lane files would already have been rewritten under the old order.
  printf 'not a directory\n' > "$ZONE/journal"
  before="$(snapshot)"

  run move 013 --to todo
  assert_failure
  assert_output --partial 'the record was not changed'

  # Not merely "the entry is somewhere" — every byte is where it was.
  assert_equal "$(snapshot)" "$before"
  run grep -c 'id: "013"' "$ZONE/lanes/backlog.yml"
  assert_output 1
}

@test "plan_move::refuses_a_record_that_does_not_validate" {
  local before
  # An id in two lanes at once. Moving inside a record that already fails would
  # produce a second defect a reader could not tell from the first, so the
  # preflight validates before anything else — which also means the rank repair
  # after the move is only ever reached from a record that was coherent.
  cat >> "$ZONE/lanes/doing.yml" << 'EOF'

  - id: "013"
    slug: oauth-hardening
    type: story
    points: 3
    summary: "A duplicate entry, present so the record fails to validate and the move must refuse before it writes."
    needs: []
EOF
  before="$(snapshot)"

  run move 006 --to backlog
  assert_failure
  assert_output --partial 'does not validate as it stands'
  assert_equal "$(snapshot)" "$before"
}

@test "plan_move::refuses_to_reopen_a_closed_entry" {
  local before
  before="$(snapshot)"

  # The terminal fields would travel into a lane whose schema forbids them, and
  # stripping them would discard a close date the journal still records. What
  # reopening means is not decided, and this verb does not decide it by accident.
  run move 002 --to todo
  assert_failure 2
  assert_output --partial 'reopening is not a transition this verb performs'
  assert_equal "$(snapshot)" "$before"
}

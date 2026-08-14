#!/usr/bin/env bats
# The record library's derived answers.
#
# Every consumer reads the record here, so a fact this file gets wrong is a fact
# the gate and the views get wrong together — and agreeing on a wrong answer is
# the one failure the shared library cannot catch for itself. The cases drive the
# library directly rather than through a verb, because a verb's own rendering
# would sit between the assertion and the thing asserted.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  LIB="$PROJECT_DIR/lib/record.sh"
  export LIB
}

# Run a snippet with the library sourced and a record scanned. The sink prints,
# so a case can assert on what the scan reported as easily as on what it filled.
with_record() { # with_record <zone> <snippet>
  bash -c '
    set -euo pipefail
    shopt -s inherit_errexit
    source "$0"
    sink() { printf "sink: %s: %s\n" "$1" "$2"; }
    plan::record::scan "$1/lanes" sink
    plan::record::scan_questions "$1/open-questions.md"
    eval "$2"
  ' "$LIB" "$1" "$2"
}

# A zone with the lane files given as `<lane>=<id>[:<needs>] ...`, and nothing
# else. The graph cases need a record whose edges they state outright; the
# fixture's edges are a worked example's, and changing them to suit a case would
# make the example answer to the tests instead of the other way round.
graph_zone() { # graph_zone <spec...> -> <zone>
  local zone="$BATS_TEST_TMPDIR/graph" lane entry id needs seen
  mkdir -p "$zone/lanes"
  for lane in backlog todo doing review closed; do
    printf 'lane: %s\nstories:\n' "$lane" > "$zone/lanes/$lane.yml"
  done
  for entry in "$@"; do
    lane="${entry%%=*}"
    entry="${entry#*=}"
    id="${entry%%:*}"
    needs=""
    [ "$id" = "$entry" ] || needs="${entry#*:}"
    {
      printf '\n  - id: "%s"\n    slug: entry-%s\n    type: story\n    points: 1\n' "$id" "$id"
      printf '    needs: [%s]\n' "$(printf '%s' "$needs" | sed 's/[^ ]\+/"&"/g; s/ /, /g')"
      [ "$lane" != closed ] || printf '    outcome: done\n    closed: "2026-01-01"\n'
    } >> "$zone/lanes/$lane.yml"
  done
  printf '%s\n' "$zone"
}

@test "record::summary_is_kept: the scan records the summary rather than discarding it" {
  local zone
  zone="$(copy_fixture summary)"

  run with_record "$zone" 'printf "%s\n" "${SUMMARY_OF[013]:-MISSING}"'
  assert_success
  refute_output --partial MISSING
  # The fixture's own words, so the case fails on a summary silently replaced as
  # readily as on one dropped.
  assert_output --partial 'stable subject claim'
}

@test "record::blocking_reaches_every_reader: a verb sees a blocked entry, not only the linter" {
  local zone
  zone="$(copy_fixture blocking)"

  # The fixture blocks 013, which sits in backlog and is therefore not the head
  # of any work lane. Repointing the question at the head of doing is what puts
  # the blocked entry in front of a verb.
  sed -i 's/^Blocks: 013 /Blocks: 004 /' "$zone/open-questions.md"

  run with_record "$zone" '
    plan::record::eligible 004 && printf "eligible\n" || printf "blocked\n"
  '
  assert_success
  assert_output blocked

  # And the same answer through the verb, which is the half that regressed
  # silently while only the linter filled the blocking set.
  run "$PLAN" next "$zone"
  assert_success
  assert_line --index 0 --partial '004'
  assert_output --partial 'blocked by an open question'
}

@test "record::story_path: the helper agrees with the linter's filename check both ways" {
  local zone
  zone="$(copy_fixture path)"

  run with_record "$zone" '
    for id in "${ALL_IDS[@]}"; do
      path="$(plan::record::story_path "$1" "$id")"
      [ -f "$path" ] || printf "missing %s -> %s\n" "$id" "$path"
    done
    printf "checked %s\n" "${#ALL_IDS[@]}"
  '
  assert_success
  refute_output --partial missing
  assert_output --partial 'checked'

  # The other direction: a file the helper would no longer name is a file the
  # linter rejects, so the two cannot drift into disagreeing about one entry.
  mv "$zone/stories/013-"*.md "$zone/stories/013-not-the-slug.md"
  run check "$zone"
  assert_failure
  assert_output --partial '013'
}

@test "record::topological_order: a known graph yields a known order" {
  local zone
  zone="$(graph_zone todo=001 todo=002:001 todo=003:002 backlog=004:001)"

  run with_record "$zone" 'plan::record::topo_order sink | tr "\n" " "'
  assert_success
  # 001 frees both 002 and 004. The tie goes to 002, because todo outranks
  # backlog — and it is a real tie: the edges say nothing about which comes
  # first, so the answer has to come from where the record puts them.
  assert_output '001 002 003 004 '
}

@test "record::ties_keep_position: entries the edges leave free keep record order" {
  local zone
  zone="$(graph_zone todo=005 todo=001 todo=003)"

  run with_record "$zone" 'plan::record::topo_order sink | tr "\n" " "'
  assert_success
  # No edges at all, so the answer is the record's own order and emphatically
  # not a sort of the ids.
  assert_output '005 001 003 '
}

@test "record::cycle_is_reported: a cycle reaches the sink instead of looping" {
  local zone
  zone="$(graph_zone todo=001:002 todo=002:001 todo=003)"

  run with_record "$zone" 'plan::record::topo_order sink || printf "exit-nonzero\n"'
  assert_success
  assert_output --partial 'dependency cycle among:'
  assert_output --partial '001'
  assert_output --partial '002'
  assert_output --partial 'exit-nonzero'
  # The entry outside the cycle is still ordered: withholding it would make an
  # unrelated defect look like a failure to answer at all.
  assert_line '003'
}

@test "record::eligible_ids: the antichain excludes closed, blocked, and dependent entries" {
  local zone
  zone="$(graph_zone closed=001 todo=002:001 todo=003:002 todo=004)"

  run with_record "$zone" 'plan::record::eligible_ids | tr "\n" " "'
  assert_success
  # 001 is closed and so is not startable; 003 waits on 002; 002 and 004 are free.
  assert_output '002 004 '
}

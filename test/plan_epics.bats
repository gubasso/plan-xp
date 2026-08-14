#!/usr/bin/env bats
# The epic rollup, and the arithmetic underneath it.
#
# Every number here traces to an entry the record already holds. The cases build
# a zone whose outcomes they state outright, because the point of each is what
# one outcome contributes — and a fixture chosen to look realistic would leave
# that reading to inference.

setup() {
  load 'test_helper/common-setup'
  _common_setup
}

# A zone with one epic document and the entries given as
# `<lane>=<id>:<points>[:<outcome>[:<successor>]]`.
epic_zone() { # epic_zone <epic id> <entry...> -> <zone>
  local root="$BATS_TEST_TMPDIR/project" zone epic="$1" lane entry id points outcome succ
  shift
  zone="$root/docs/plan"
  mkdir -p "$zone/lanes" "$zone/epics" "$zone/stories"
  # A zone is found by walking up to the config, so a bare directory of lane
  # files is not a zone any verb can resolve.
  write_config "$root" docs/plan
  for lane in backlog todo doing review closed; do
    printf 'lane: %s\nstories:\n' "$lane" > "$zone/lanes/$lane.yml"
  done
  [ "$epic" = none ] || printf '# %s — An End State\n' "$epic" \
    > "$zone/epics/$epic-an-end-state.md"

  for entry in "$@"; do
    lane="${entry%%=*}"
    entry="${entry#*=}"
    IFS=: read -r id points outcome succ <<< "$entry"
    {
      printf '\n  - id: "%s"\n    slug: entry-%s\n    type: story\n' "$id" "$id"
      printf '    points: %s\n    needs: []\n    epic: "%s"\n' "$points" "$epic"
      [ "$lane" != closed ] || {
        printf '    outcome: %s\n    closed: "2026-01-01"\n' "${outcome:-done}"
        [ -z "$succ" ] || printf '    succeeded_by: "%s"\n' "$succ"
      }
    } >> "$zone/lanes/$lane.yml"
  done
  printf '%s\n' "$zone"
}

epics() { # epics <zone>
  "$PLAN" epics "$1"
}

@test "plan_epics::empty_epic: an epic no entry has joined renders at zero" {
  local zone
  zone="$(epic_zone 001)"

  run epics "$zone"
  assert_success
  # Present and at zero, not omitted: an end state nobody has started is exactly
  # the one a reader is looking for.
  assert_output --partial '001'
  assert_output --partial '0/0'
  assert_output --partial '0 open'
}

@test "plan_epics::cut_arithmetic: a cut member counts in the denominator alone" {
  local zone
  zone="$(epic_zone 001 closed=010:3:done closed=011:5:cut)"

  run epics "$zone"
  assert_success
  # 3 of 8: the cut work was scoped and dropped, so the total is what was
  # promised and the numerator is what arrived.
  assert_output --partial '3/8'
  assert_output --partial '0 open'
}

@test "plan_epics::reshaped_arithmetic: a reshaped member counts through its successor" {
  local zone
  zone="$(epic_zone 001 closed=010:3:reshaped:011 closed=011:2:done)"

  run epics "$zone"
  assert_success
  # Both deliver: 010's points arrive through 011, and 011's arrive directly.
  # Counting 010 as nothing would lose re-scoped work; counting it twice would
  # inflate the same judgment.
  assert_output --partial '5/5'
}

@test "plan_epics::reshaped_into_a_cut_delivers_nothing" {
  local zone
  zone="$(epic_zone 001 closed=010:3:reshaped:011 closed=011:2:cut)"

  run epics "$zone"
  assert_success
  # The chain ends in a cut, so nothing arrived — through entries that each
  # looked accounted for.
  assert_output --partial '0/5'
}

@test "plan_epics::finished_is_quiet: an epic whose members all closed is not stale" {
  local zone
  zone="$(epic_zone 001 closed=010:3:done closed=011:2:done)"

  run epics "$zone"
  assert_success
  assert_output --partial '5/5'
  assert_output --partial '0 open'
  # No verdict on whether it should be retired. There is no threshold a tool can
  # pick, so it does not pick one.
  refute_output --partial 'stale'
  refute_output --partial 'retire'
}

@test "plan_epics::no_epics_is_zero: an empty epics directory exits 0 and prints nothing" {
  local zone
  zone="$(epic_zone none)"
  rmdir "$zone/epics"

  run epics "$zone"
  assert_success
  assert_output ''
}

@test "plan_epics::open_counts_entries_not_closed" {
  local zone
  zone="$(epic_zone 001 closed=010:3:done todo=011:2 backlog=012:5)"

  run epics "$zone"
  assert_success
  assert_output --partial '3/10'
  assert_output --partial '2 open'
}

@test "plan_epics::survives_a_pipe: stripping the escapes leaves the numbers readable" {
  local zone
  zone="$(epic_zone 001 closed=010:3:done todo=011:5)"

  run bash -c "'$PLAN' epics '$zone' | sed 's/\x1b\[[0-9;]*m//g'"
  assert_success
  assert_output --partial '3/8'
  assert_output --partial '1 open'
}

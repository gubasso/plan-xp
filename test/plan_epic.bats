#!/usr/bin/env bats
# Resolving one epic into its execution plan.
#
# The plan is a projection: every number and every edge here already exists in
# the record, and this verb chooses none of them. So each case states the record
# it wants and asserts what the projection must therefore say — a fixture chosen
# to look realistic would leave the reading to inference.

setup() {
  load 'test_helper/common-setup'
  _common_setup
}

# A zone from `<lane>=<id>:<points>:<epic>[:<needs>[:<outcome>[:<successor>]]]`,
# with an epic document per distinct epic named.
plan_zone() { # plan_zone <entry...> -> <zone>
  local root="$BATS_TEST_TMPDIR/project" zone lane entry id points epic needs outcome succ
  zone="$root/docs/plan"
  mkdir -p "$zone/lanes" "$zone/epics" "$zone/stories"
  write_config "$root" docs/plan
  for lane in backlog todo doing review closed; do
    printf 'lane: %s\nstories:\n' "$lane" > "$zone/lanes/$lane.yml"
  done

  for entry in "$@"; do
    lane="${entry%%=*}"
    entry="${entry#*=}"
    IFS=: read -r id points epic needs outcome succ <<< "$entry"
    [ -f "$zone/epics/$epic-an-end-state.md" ] \
      || printf '# %s — An End State\n' "$epic" > "$zone/epics/$epic-an-end-state.md"
    printf '# %s — Entry %s\n' "$id" "$id" > "$zone/stories/$id-entry-$id.md"
    {
      printf '\n  - id: "%s"\n    slug: entry-%s\n    type: story\n' "$id" "$id"
      printf '    points: %s\n' "$points"
      printf '    needs: [%s]\n' "$(printf '%s' "${needs:-}" | sed 's/[^ ]\+/"&"/g; s/ /, /g')"
      printf '    epic: "%s"\n' "$epic"
      [ "$lane" != closed ] || {
        printf '    outcome: %s\n    closed: "2026-01-01"\n' "${outcome:-done}"
        [ -z "$succ" ] || printf '    succeeded_by: "%s"\n' "$succ"
      }
    } >> "$zone/lanes/$lane.yml"
  done
  printf '%s\n' "$zone"
}

# The section under a heading, so a case asserts about one group rather than
# about the whole output — where a line from the other group would satisfy it.
group() { # group <output> <heading>
  printf '%s\n' "$1" | awk -v h="$2" '
    $0 == h { grab = 1; next }
    grab && /^[a-z]/ { exit }
    grab && NF { print }
  '
}

@test "plan_epic::outside_prerequisites: a member's prerequisite outside the epic appears, marked" {
  local zone out
  zone="$(plan_zone todo=010:3:002 todo=011:2:001:010)"

  run "$PLAN" epic 001 "$zone"
  assert_success
  out="$output"
  # 010 serves a different epic and 011 cannot start without it. A plan that
  # filtered to members would omit it and could not be executed.
  assert_output --partial '010'
  assert_output --partial 'serves 002'
}

@test "plan_epic::eligible_and_blocked: the two groups partition, and blocked names its ids" {
  local zone out
  zone="$(plan_zone todo=010:3:001 todo=011:2:001:010)"

  run "$PLAN" epic 001 "$zone"
  assert_success
  out="$output"

  assert_equal "$(group "$out" 'eligible now' | awk '{print $1}')" '010'
  assert_equal "$(group "$out" blocked | awk '{print $1}')" '011'
  assert_regex "$(group "$out" blocked)" 'needs 010'
}

@test "plan_epic::question_blocking: an entry an open question blocks is not eligible" {
  local zone out
  zone="$(plan_zone todo=010:3:001)"
  cat > "$zone/open-questions.md" << 'EOF'
# Open questions

## Q-001 — Undecided

Raised: 2026-01-01.
Blocks: 010 — the shape is not settled.
Exit: a decision record.
EOF

  run "$PLAN" epic 001 "$zone"
  assert_success
  out="$output"
  assert_equal "$(group "$out" 'eligible now')" ''
  assert_regex "$(group "$out" blocked)" 'an open question'
}

@test "plan_epic::cut_arithmetic: a cut member counts in the denominator alone" {
  local zone
  zone="$(plan_zone closed=010:3:001::done closed=011:5:001::cut)"

  run "$PLAN" epic 001 "$zone"
  assert_success
  assert_line --index 0 --partial '3/8 pts'
  assert_line --index 0 --partial '0 open'
}

@test "plan_epic::reshaped_arithmetic: a reshaped member counts through its successor" {
  local zone
  zone="$(plan_zone closed=010:3:001::reshaped:011 closed=011:2:001::done)"

  run "$PLAN" epic 001 "$zone"
  assert_success
  assert_line --index 0 --partial '5/5 pts'
}

@test "plan_epic::empty_epic: an epic with no members exits 0 and reports zero" {
  local zone
  zone="$(plan_zone todo=010:3:002)"
  printf '# 001 — An End State\n' > "$zone/epics/001-an-end-state.md"

  run "$PLAN" epic 001 "$zone"
  assert_success
  assert_line --index 0 --partial '0/0 pts'
  assert_line --index 0 --partial '0 open'
}

@test "plan_epic::ties_keep_position: entries the edges leave unordered keep record position" {
  local zone out
  zone="$(plan_zone todo=012:1:001 todo=010:1:001 todo=011:1:001)"

  run "$PLAN" epic 001 "$zone"
  assert_success
  out="$output"
  # No edges at all, so the order is the record's own and emphatically not a
  # sort of the ids. An order chosen any other way would be priority.
  assert_equal "$(group "$out" 'eligible now' | awk '{print $1}' | tr '\n' ' ')" '012 010 011 '
}

@test "plan_epic::unknown_id_is_usage: an unknown id exits 2 and names the directory searched" {
  local zone
  zone="$(plan_zone todo=010:3:001)"

  run "$PLAN" epic 999 "$zone"
  assert_failure 2
  assert_output --partial '999'
  assert_output --partial "$zone/epics"
}

@test "plan_epic::bare_lists_ids: a bare invocation lists the epic ids and exits 0" {
  local zone
  zone="$(plan_zone todo=010:3:001 todo=011:3:002)"

  run "$PLAN" epic "$zone"
  assert_success
  assert_line --index 0 --partial '001'
  assert_line --index 1 --partial '002'
  # Not the rollup: a near-identical name that answered a different question
  # would be a trap rather than a signpost.
  refute_output --partial 'open'
}

@test "plan_epic::help_names_the_other_verb: --help says plan epics exists" {
  run "$PLAN" epic --help
  assert_success
  assert_output --partial 'plan epics'
}

@test "plan_epic::survives_a_pipe: stripping the escapes leaves the plan readable" {
  local zone
  zone="$(plan_zone todo=010:3:001 todo=011:2:001:010)"

  run bash -c "'$PLAN' epic 001 '$zone' | sed 's/\x1b\[[0-9;]*m//g'"
  assert_success
  assert_output --partial 'eligible now'
  assert_output --partial 'blocked'
  assert_output --partial 'docs/plan/stories/010-entry-010.md'
}

@test "plan_epic::paths_are_project_relative" {
  local zone
  zone="$(plan_zone todo=010:3:001)"

  run "$PLAN" epic 001 "$zone"
  assert_success
  assert_output --partial 'docs/plan/stories/010-entry-010.md'
  # An absolute path would name a machine rather than a project, and a consumer
  # joining it to a root it already knows would get nonsense.
  refute_output --partial "$zone/stories"
}

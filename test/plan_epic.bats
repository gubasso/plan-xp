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
    printf 'lane: %s\nstories: []\n' "$lane" > "$zone/lanes/$lane.yml"
  done

  for entry in "$@"; do
    lane="${entry%%=*}"
    entry="${entry#*=}"
    IFS=: read -r id points epic needs outcome succ <<< "$entry"
    [ -f "$zone/epics/$epic-an-end-state.md" ] \
      || printf '# %s — An End State\n' "$epic" > "$zone/epics/$epic-an-end-state.md"
    # A story document the linter accepts, not a stub: a case that reaches for
    # `validate` needs the whole zone to be coherent, or it fails on the fixture
    # rather than on what it set out to test.
    story_doc "$zone" "$id"
    # The first entry replaces the empty flow sequence; the schema owns that
    # shape and a case that reaches for `validate` has to satisfy it.
    sed -i 's/^stories: \[\]$/stories:/' "$zone/lanes/$lane.yml"
    {
      printf '\n  - id: "%s"\n    slug: entry-%s\n    type: story\n' "$id" "$id"
      printf '    points: %s\n' "$points"
      printf '    summary: "A fixture entry, long enough to clear the sixty character floor the schema puts on this field."\n'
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

story_doc() { # story_doc <zone> <id>
  cat > "$1/stories/$2-entry-$2.md" << EOF
# $2 — Entry $2

## Goal

A fixture entry.

## Example

\`\`\`text
nothing
\`\`\`

## Core

A fixture entry.

## In scope

- A fixture entry.

## Out of scope

- Anything else.

## Governed by

- Nothing.

## Amends

- Nothing.

## Acceptance

- Nothing.

## Tasks

- [ ] Nothing.

## Rabbit holes

- Nothing.

## Done when

Never.

## Revisions

None.
EOF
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

# --- the machine format ---

@test "plan_epic_json::validates: the payload validates against the shipped schema" {
  local zone
  zone="$(plan_zone todo=010:3:001 todo=011:2:001:010 closed=012:1:002::done)"

  "$PLAN" epic 001 --json "$zone" > "$BATS_TEST_TMPDIR/out.json"
  run check-jsonschema --schemafile \
    "$PROJECT_DIR/share/schema/plan-epic.schema.json" "$BATS_TEST_TMPDIR/out.json"
  assert_success
}

@test "plan_epic_json::schema_is_closed: the schema rejects an additional property" {
  local zone
  zone="$(plan_zone todo=010:3:001)"

  "$PLAN" epic 001 --json "$zone" \
    | sed 's/"open":/"invented_field": 1, "open":/' > "$BATS_TEST_TMPDIR/extra.json"
  run check-jsonschema --schemafile \
    "$PROJECT_DIR/share/schema/plan-epic.schema.json" "$BATS_TEST_TMPDIR/extra.json"
  assert_failure
}

@test "plan_epic_json::parses: the payload a legal record produces is JSON a parser takes" {
  local zone
  zone="$(plan_zone todo=010:3:001 todo=011:2:001:010 closed=012:5:001::done)"

  run bash -c "'$PLAN' epic 001 --json '$zone' | python3 -c 'import json,sys; json.load(sys.stdin)'"
  assert_success
}

@test "plan_epic_json::agrees_with_the_render: both formats report one answer" {
  local zone json render
  zone="$(plan_zone todo=010:3:001 todo=011:2:001:010 closed=012:5:001::done)"

  json="$("$PLAN" epic 001 --json "$zone")"
  render="$("$PLAN" epic 001 "$zone")"

  # The same points, from the same computation.
  assert_regex "$render" '5/10 pts'
  assert_equal "$(printf '%s' "$json" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["closed_points"], d["total_points"])')" '5 10'

  # And the same partition, in the same order.
  assert_equal \
    "$(printf '%s' "$json" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(" ".join(e["id"] for e in d["eligible"]))')" \
    "$(group "$render" 'eligible now' | awk '{print $1}' | tr '\n' ' ' | sed 's/ $//')"
}

@test "plan_epic_json::empty_epic: an epic with no members emits empty arrays, not nulls" {
  local zone
  zone="$(plan_zone todo=010:3:002)"
  printf '# 001 — An End State\n' > "$zone/epics/001-an-end-state.md"

  run bash -c "'$PLAN' epic 001 --json '$zone' | python3 -c 'import json,sys; d=json.load(sys.stdin); print(type(d[\"eligible\"]).__name__, len(d[\"eligible\"]), len(d[\"blocked\"]))'"
  assert_success
  assert_output 'list 0 0'
}

@test "plan_epic_json::no_dependency: emission succeeds with the optional tools absent" {
  local zone
  zone="$(plan_zone todo=010:3:001 todo=011:2:001:010)"

  # A format that degrades is not a format. jq and gum are both optional, and
  # neither may be reachable from the emitter.
  run env PATH="$(path_without jq)" "$PLAN" epic 001 --json "$zone"
  assert_success
  assert_output --partial '"eligible"'

  run env PATH="$(path_without gum)" "$PLAN" epic 001 --json "$zone"
  assert_success
  assert_output --partial '"eligible"'
}

@test "plan_epic_json::serves_is_null_when_an_entry_carries_no_epic" {
  local zone
  zone="$(plan_zone todo=011:2:001:010)"
  # 010 carries no epic at all, and is reached only as a prerequisite.
  cat >> "$zone/lanes/todo.yml" << 'EOF'

  - id: "010"
    slug: entry-010
    type: story
    points: 3
    summary: "A fixture entry, long enough to clear the sixty character floor the schema puts on this field."
    needs: []
EOF
  printf '# 010 — Entry 010\n' > "$zone/stories/010-entry-010.md"

  run bash -c "'$PLAN' epic 001 --json '$zone' | python3 -c 'import json,sys; d=json.load(sys.stdin); print([e[\"serves\"] for e in d[\"eligible\"]])'"
  assert_success
  # null and not an empty string: serving no epic is a different fact from an
  # epic that is unknown, and a consumer branching on it needs the difference.
  assert_output '[None]'
}

@test "plan_epic_json::bare_lists_ids_under_the_flag" {
  local zone
  zone="$(plan_zone todo=010:3:001 todo=011:3:002)"

  "$PLAN" epic --json "$zone" > "$BATS_TEST_TMPDIR/listing.json"
  # A listing is its own shape, and a shipped format owes a shipped schema — the
  # obligation ADR-0027 puts on any verb that offers one, whether the payload is
  # large or two fields wide.
  run check-jsonschema --schemafile \
    "$PROJECT_DIR/share/schema/plan-epic-list.schema.json" "$BATS_TEST_TMPDIR/listing.json"
  assert_success

  run bash -c "python3 -c 'import json,sys; print(\" \".join(e[\"id\"] for e in json.load(open(sys.argv[1]))))' '$BATS_TEST_TMPDIR/listing.json'"
  assert_success
  assert_output '001 002'

  # And it is a listing, not the rollup: no points, no completion.
  run bash -c "python3 -c 'import json,sys; print(sorted(json.load(open(sys.argv[1]))[0]))' '$BATS_TEST_TMPDIR/listing.json'"
  assert_output "['id', 'slug']"
}

# --- the plan as a file ---
#
# Four properties separate this from a second store, and each is a case rather
# than a sentence: rewritten every call, read back by no verb, required by no
# check, and absent from every commit. Together they mean a contributor who
# never produces one loses no capability.

@test "plan_epic_write::prints_the_path_and_writes_the_payload" {
  local zone path
  zone="$(plan_zone todo=010:3:001)"

  run env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epic 001 --write "$zone"
  assert_success
  path="$output"
  assert_file_exist "$path"

  # The path on stdout and nothing else: a caller that asked for a file gets the
  # one fact it did not already have.
  assert_equal "$(printf '%s\n' "$output" | wc -l)" 1

  run check-jsonschema --schemafile \
    "$PROJECT_DIR/share/schema/plan-epic.schema.json" "$path"
  assert_success
}

@test "plan_epic_write::rewritten_every_call: the file never accumulates" {
  local zone path before after
  zone="$(plan_zone todo=010:3:001)"

  path="$(env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epic 001 --write "$zone")"
  before="$(cat "$path")"

  # The record changes; the file must follow rather than gain a second plan.
  cat >> "$zone/lanes/todo.yml" << 'EOF'

  - id: "011"
    slug: entry-011
    type: story
    points: 2
    summary: "A fixture entry, long enough to clear the sixty character floor the schema puts on this field."
    needs: []
    epic: "001"
EOF
  printf '# 011 — Entry 011\n' > "$zone/stories/011-entry-011.md"

  env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epic 001 --write "$zone" > /dev/null
  after="$(cat "$path")"

  refute [ "$before" = "$after" ]
  run bash -c "python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))[\"total_points\"])' '$path'"
  assert_output 5
}

@test "plan_epic_write::read_by_no_verb: a corrupt cache changes no answer" {
  local zone path
  zone="$(plan_zone todo=010:3:001)"
  path="$(env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epic 001 --write "$zone")"
  printf 'this is not json, and nothing may care\n' > "$path"

  # Every verb that could plausibly consult it, run against a cache that would
  # break any reader. If one of these ever fails, the cache became a store.
  run env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epic 001 "$zone"
  assert_success
  assert_line --index 0 --partial '0/3 pts'

  run env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epics "$zone"
  assert_success
  run env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" next "$zone"
  assert_success
  run env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" validate "$zone"
  assert_success
}

@test "plan_epic_write::required_by_no_check: validation passes with no cache at all" {
  local zone
  zone="$(plan_zone todo=010:3:001)"

  # An empty cache directory, and a HOME with nowhere to write one.
  run env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/empty-cache" "$PLAN" validate "$zone"
  assert_success
  # The linter directly: `env` runs a program, and the `check` helper is a shell
  # function, so routing through it here would exit 127 and prove nothing.
  run env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/empty-cache" \
    PLAN_XP_LIB_DIR="$PROJECT_DIR/lib" "$LINT" "$zone"
  assert_success
  assert_file_not_exist "$BATS_TEST_TMPDIR/empty-cache/plan-xp"
}

@test "plan_epic_write::absent_from_every_commit: the cache is outside the project" {
  local zone path
  zone="$(plan_zone todo=010:3:001)"
  path="$(env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epic 001 --write "$zone")"

  # Outside the project root, so no commit can carry it and no .gitignore entry
  # is needed to keep it out. A path inside the tree would need both.
  refute [ "${path#"$BATS_TEST_TMPDIR/project"}" != "$path" ]
  assert_regex "$path" '/cache/plan-xp/'
}

@test "plan_epic_write::honours_xdg_cache_home" {
  local zone path
  zone="$(plan_zone todo=010:3:001)"

  path="$(env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/xdg" "$PLAN" epic 001 --write "$zone")"
  assert_regex "$path" "^$BATS_TEST_TMPDIR/xdg/plan-xp/"

  # And falls back to the specified default rather than inventing one.
  path="$(env -u XDG_CACHE_HOME HOME="$BATS_TEST_TMPDIR/home" "$PLAN" epic 001 --write "$zone")"
  assert_regex "$path" "^$BATS_TEST_TMPDIR/home/\\.cache/plan-xp/"
}

@test "plan_epic_write::two_projects_do_not_collide" {
  local a b
  a="$(plan_zone todo=010:3:001)"
  # Two checkouts of one project under different parents, which is the shape a
  # basename cannot tell apart and the shape a machine actually holds.
  mkdir -p "$BATS_TEST_TMPDIR/elsewhere"
  cp -R "$BATS_TEST_TMPDIR/project" "$BATS_TEST_TMPDIR/elsewhere/project"
  b="$BATS_TEST_TMPDIR/elsewhere/project/docs/plan"

  local pa pb
  pa="$(env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epic 001 --write "$a")"
  pb="$(env XDG_CACHE_HOME="$BATS_TEST_TMPDIR/cache" "$PLAN" epic 001 --write "$b")"
  refute [ "$pa" = "$pb" ]
}

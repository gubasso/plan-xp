# shellcheck shell=bash
: 'desc: plan epics — every epic, what serves it, and what remains'

# One row per document under `epics/`. Membership is searched from the entries,
# which is the one direction it runs: the document holds no member list, so this
# answer cannot disagree with a second copy of it.
#
# Completion is derived here and stored nowhere. An epic whose members have all
# closed is finished rather than stale — there is no threshold a tool can pick
# for when an end state should be retired, and pretending otherwise would put a
# judgment in a view.

plan::cmd::epics() { # epics [--json] [<plan-dir>]
  local json=0
  local -a rest=()
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --json)
        json=1
        shift
        ;;
      --help)
        plan::cmd::epics::usage
        return 0
        ;;
      --*) plan::helpers::die -c 2 "epics: unknown option $1" ;;
      *)
        rest+=("$1")
        shift
        ;;
    esac
  done
  [ "${#rest[@]}" -le 1 ] || plan::helpers::die -c 2 "epics takes at most one plan directory"
  plan::core::resolve_zone "${rest[0]:-}"

  plan::record::scan "$PLAN_ZONE_DIR/lanes" plan::epics::note

  if [ "$json" -eq 1 ]; then
    plan::epics::json
    return 0
  fi

  # Two passes: the widest label decides the column, so the bars start together
  # and a reader compares them by eye rather than by reading each number. One
  # pass would have to guess a width, and a guessed width is a truncation rule
  # nobody agreed to.
  local id slug stats closed total open label width=24 pad=0
  local -a rows=()
  while read -r id; do
    [ -n "$id" ] || continue
    slug="$(plan::record::epic_slug "$PLAN_ZONE_DIR" "$id")"
    label="$id  $slug"
    [ "${#label}" -le "$pad" ] || pad="${#label}"
    stats="$(plan::record::epic_members "$id" | plan::record::epic_points)"
    read -r closed total open <<<"$stats"
    rows+=("$label"$'\t'"$closed"$'\t'"$total"$'\t'"$open")
  done < <(plan::record::epic_ids "$PLAN_ZONE_DIR")

  local row
  for row in ${rows[@]+"${rows[@]}"}; do
    IFS=$'\t' read -r label closed total open <<<"$row"
    printf '%s\t%s\t%s\n' "$(printf '%-*s' "$pad" "$label")" "$closed" "$total" \
      | plan::render::hbar --width "$width" \
      | while IFS= read -r drawn; do printf '%s  %s open\n' "$drawn" "$open"; done
  done

  # An empty epics/ is an answer and the answer is nothing. A view that said so
  # in a sentence would be a line a caller has to recognise and strip.
  return 0
}

plan::epics::note() { # note <location> <message>
  plan::helpers::warn "$1: $2"
}

plan::cmd::epics::usage() {
  printf 'usage: plan epics [--json] [PLAN_DIR]\n\n'
  printf '  (no flag)  one row per epic: points closed over total, and what is open\n'
  printf '  --json     the same rollup as a parseable object\n\n'
  printf 'See also: plan epic <id>, which resolves one epic into its execution\n'
  printf 'plan and names its members. This verb answers about all; that one\n'
  printf 'answers about one.\n'
}

# The same arithmetic the single-epic plan reads, so a composing view takes the
# number from here rather than recomputing it. An agreement case fails the moment
# the two diverge, which is the whole reason it exists.
plan::epics::json() {
  local id slug stats closed total open first=1
  printf '{\n  "epics": [\n'
  while read -r id; do
    [ -n "$id" ] || continue
    slug="$(plan::record::epic_slug "$PLAN_ZONE_DIR" "$id")"
    stats="$(plan::record::epic_members "$id" | plan::record::epic_points)"
    read -r closed total open <<<"$stats"
    [ "$first" -eq 1 ] || printf ',\n'
    printf '    {"id": "%s", "slug": "%s", "closed_points": %s, "total_points": %s, "open": %s, "closed_out": %s}' \
      "$id" "$(plan::render::json_escape "$slug")" "$closed" "$total" "$open" \
      "$([ "$open" -eq 0 ] && printf true || printf false)"
    first=0
  done < <(plan::record::epic_ids "$PLAN_ZONE_DIR")
  [ "$first" -eq 1 ] || printf '\n'
  printf '  ]\n}\n'
}

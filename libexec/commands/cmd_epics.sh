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

plan::cmd::epics() { # epics [<plan-dir>]
  [ "$#" -le 1 ] || plan::helpers::die -c 2 "epics takes at most one plan directory"
  plan::core::resolve_zone "${1:-}"

  plan::record::scan "$PLAN_ZONE_DIR/lanes" plan::epics::note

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

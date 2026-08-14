# shellcheck shell=bash
: 'desc: plan next — what to start, as one parseable line'

# The verb an agent calls first, so the answer is one line of fields on stdout
# and there is no flag to ask for a machine format. Alignment is the only
# concession to a person reading it.
#
# It is a head read, never a search. R1 makes the topmost entry of todo.yml
# eligible by construction, so scanning down the lane for the first eligible one
# would paper over a record that violates the rule the ranking exists to keep.
#
# It never gates. A record it cannot fully read still has a head, and a view that
# exited non-zero on a record's content would be a second gate disagreeing with
# the first.

plan::cmd::next() { # next [<plan-dir>]
  [ "$#" -le 1 ] || plan::helpers::die -c 2 "next takes at most one plan directory"
  plan::core::resolve_zone "${1:-}"

  plan::record::scan "$PLAN_ZONE_DIR/lanes" plan::next::note
  # Without this, a question blocking the head would be invisible here and
  # visible to the gate, and the two would disagree about the same record.
  plan::record::scan_questions "$PLAN_ZONE_DIR/open-questions.md"

  local lane
  local -a ids=()
  for lane in doing todo; do
    mapfile -t ids < <(plan::record::lane_ids "$lane")
    [ "${#ids[@]}" -gt 0 ] || continue
    plan::next::line "${ids[0]}"
    return 0
  done

  # Both lanes empty is an answer, and the answer is nothing. A caller reading
  # stdout gets an empty stream rather than a sentence it has to recognise.
  return 0
}

# The scan's diagnostics reach the reader as notes rather than as failures. A
# gate reports the same facts as errors; here they are context for a line that
# was printed anyway.
plan::next::note() { # note <location> <message>
  plan::helpers::warn "$1: $2"
}

# The story path is relative to the project root, so the line reads the same from
# anywhere inside the project and names a path the reader can open from its top.
plan::next::line() { # line <id>
  local id="$1" story title
  story="$(plan::record::story_path "$PLAN_ZONE_DIR" "$id")"
  title="$(plan::record::title_of "$story" "${SLUG_OF[$id]:-}")"
  printf '%s  %s  %spt  %s\n' \
    "$id" "$title" "${POINTS_OF[$id]:-0}" "${story#"$PLAN_PROJECT_ROOT/"}"

  # The head of a work lane is eligible by construction under R1, so a blocked
  # one means the record and the ranking disagree. The line is printed either
  # way; a view that withheld an answer would be a second gate.
  [ -z "${BLOCKED_OF[$id]:-}" ] \
    || plan::helpers::warn "$id is blocked by an open question"
}

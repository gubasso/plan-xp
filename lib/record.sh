# shellcheck shell=bash
: 'desc: the one reader of a plan record: config scalars, the root walk, and the lane scan'

# Every consumer of a record reads it here, so the gate and the views cannot
# disagree about what a lane file says. Nothing in this file writes.
#
# The scan reports through a sink the caller supplies rather than to stderr. A
# gate names a bad entry as a failure and a view names it as a note, and the
# state the scan fills is the same state either one needs.

PLAN_RECORD_CONFIG_NAME=.plan-xp.yml
PLAN_RECORD_LANES=(backlog todo doing review closed)

# The record model, keyed by id, and the id order in file order per lane. A
# caller reads these after a scan; BLOCKED_OF is the one that is written from
# outside, by whatever reads the open questions, because a blocking edge lives
# in a document rather than in a lane file.
declare -A LANE_OF SLUG_OF TYPE_OF POINTS_OF NEEDS_OF EPIC_OF
declare -A OUTCOME_OF CLOSED_OF SUCC_OF LINE_OF INDEX_OF BLOCKED_OF
ALL_IDS=()

# Scalars out of .plan-xp.yml, in the same canonical flat subset the lane parser
# accepts, one level of nesting deep so `iteration.start` is reachable. It
# deliberately reads nothing else: growing this into a general YAML reader would
# put a second parser in a program that has one.
plan::record::config_value() { # config_value <file> <key|parent.child>
  awk -v key="$2" '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    function unquote(s) {
      if (s ~ /^".*"$/ || s ~ /^'"'"'.*'"'"'$/) s = substr(s, 2, length(s) - 2)
      return s
    }
    /^[ \t]*#/ || /^[ \t]*$/ { next }
    /^[A-Za-z_]+:/ {
      parent = $0; sub(/:.*$/, "", parent)
      val = $0; sub(/^[A-Za-z_]+:[ \t]*/, "", val)
      if (parent == key) { print unquote(trim(val)); exit }
      next
    }
    /^[ \t]+[A-Za-z_]+:/ {
      child = $0; sub(/^[ \t]+/, "", child); sub(/:.*$/, "", child)
      val = $0; sub(/^[ \t]+[A-Za-z_]+:[ \t]*/, "", val)
      if (parent "." child == key) { print unquote(trim(val)); exit }
    }
  ' "$1"
}

# The project root is the directory holding the config, found by walking up. It
# is what an outbound reference resolves against and what the declared plan_dir
# joins to, so nothing is derived from the depth of the directory given. A walk
# that reaches the filesystem root without finding the file has no root to offer
# and says so by failing, leaving the diagnostic to the caller that knows why it
# was walking.
plan::record::find_root() { # find_root <start dir>
  local walk
  walk="$(cd -P -- "$1" && pwd)" || return 1
  while :; do
    if [ -f "$walk/$PLAN_RECORD_CONFIG_NAME" ]; then
      printf '%s\n' "$walk"
      return 0
    fi
    [ "$walk" != / ] || return 1
    walk="$(dirname "$walk")"
  done
}

plan::record::parse_lane() { # parse_lane <file> -> line US id US key US value
  awk '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    function unquote(s) {
      if (s ~ /^".*"$/ || s ~ /^'\''.*'\''$/) s = substr(s, 2, length(s) - 2)
      return s
    }
    /^[ \t]*#/ || /^[ \t]*$/ { next }
    /^[A-Za-z_]+:/ {
      key = $0; sub(/:.*$/, "", key)
      val = $0; sub(/^[A-Za-z_]+:[ \t]*/, "", val)
      if (key == "stories") next
      printf "%d\037\037%s\037%s\n", NR, key, unquote(trim(val)); next
    }
    /^[ \t]*-[ \t]+id:/ {
      val = $0; sub(/^[ \t]*-[ \t]+id:[ \t]*/, "", val)
      id = unquote(trim(val))
      printf "%d\037%s\037id\037%s\n", NR, id, id; next
    }
    /^[ \t]+[a-z_]+:/ {
      if (id == "") { printf "%d\037\037!orphan-field\037%s\n", NR, $0; next }
      key = $0; sub(/^[ \t]+/, "", key); sub(/:.*$/, "", key)
      val = $0; sub(/^[ \t]+[a-z_]+:[ \t]*/, "", val)
      printf "%d\037%s\037%s\037%s\n", NR, id, key, unquote(trim(val)); next
    }
    { printf "%d\037%s\037!unparsed\037%s\n", NR, id, $0 }
  ' "$1"
}

plan::record::flow_list() { # flow_list <raw> -> space-separated ids, or !badlist
  local raw="$1"
  case "$raw" in
    "[]" | "") printf '' ;;
    \[*\])
      printf '%s' "${raw:1:${#raw}-2}" \
        | tr ',' '\n' \
        | sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s/^"//; s/"$//; s/^'\''//; s/'\''$//' \
        | grep -v '^$' | tr '\n' ' '
      ;;
    *) printf '!badlist' ;;
  esac
}

# The five lane files, in one pass, filling the model above. Every fact it
# cannot record is handed to the sink as a location and a message; the sink
# decides whether that is a gate, a note, or nothing.
plan::record::scan() { # scan <lane dir> <sink>
  local lane_dir="$1" sink="$2"
  local lane file declared_lane index ln id key val loc parsed

  for lane in "${PLAN_RECORD_LANES[@]}"; do
    file="$lane_dir/$lane.yml"
    if [ ! -f "$file" ]; then
      "$sink" "$file" "missing lane file (all five lanes must exist, even when empty)"
      continue
    fi

    declared_lane=""
    index=0
    while IFS=$'\037' read -r ln id key val; do
      loc="$file:$ln"
      # shellcheck disable=SC2034  # the model is read by this file's consumers
      case "$key" in
        '!orphan-field') "$sink" "$loc" "field outside any entry: $val" ;;
        '!unparsed') "$sink" "$loc" "not in canonical form: $val" ;;
        lane) declared_lane="$val" ;;
        id)
          index=$((index + 1))
          if [ -n "${LANE_OF[$id]:-}" ]; then
            "$sink" "$loc" "id $id already appears in ${LANE_OF[$id]}.yml"
          else
            ALL_IDS+=("$id")
          fi
          LANE_OF[$id]="$lane"
          INDEX_OF[$id]="$index"
          LINE_OF[$id]="$loc"
          NEEDS_OF[$id]=""
          ;;
        slug) SLUG_OF[$id]="$val" ;;
        type) TYPE_OF[$id]="$val" ;;
        points) POINTS_OF[$id]="$val" ;;
        # The schema owns the slug pattern; this only records the reference.
        epic) EPIC_OF[$id]="$val" ;;
        # The schema owns every bound on the summary, and an overlong one breaks
        # nothing at runtime, so the scan records the field and judges none of it.
        summary | note | tags) ;;
        outcome) OUTCOME_OF[$id]="$val" ;;
        closed) CLOSED_OF[$id]="$val" ;;
        succeeded_by) SUCC_OF[$id]="$val" ;;
        needs)
          parsed="$(plan::record::flow_list "$val")"
          if [ "$parsed" = "!badlist" ]; then
            "$sink" "$loc" 'needs must be a flow sequence on one line, e.g. needs: ["006", "007"]'
          else
            NEEDS_OF[$id]="$parsed"
          fi
          ;;
        *) "$sink" "$loc" "unknown field '$key' (the schema owns the field list)" ;;
      esac
    done < <(plan::record::parse_lane "$file")

    [ "$declared_lane" = "$lane" ] \
      || "$sink" "$file" "lane: '$declared_lane' does not match the file name '$lane'"
  done
}

plan::record::is_closed() { # is_closed <id>
  [ "${LANE_OF[$1]:-}" = closed ]
}

# Eligibility is the whole of R1: every dependency closed, and no open question
# naming it. The blocking half comes from BLOCKED_OF, which the caller fills.
plan::record::eligible() { # eligible <id>
  local id="$1" need
  [ -z "${BLOCKED_OF[$id]:-}" ] || return 1
  for need in ${NEEDS_OF[$id]:-}; do
    plan::record::is_closed "$need" || return 1
  done
}

plan::record::lane_ids() { # lane_ids <lane>
  local lane="$1" id
  for id in "${ALL_IDS[@]}"; do
    [ "${LANE_OF[$id]}" = "$lane" ] && printf '%s %s\n' "${INDEX_OF[$id]}" "$id"
  done | sort -n | cut -d' ' -f2
}

# The title a lane entry deliberately does not carry. The record holds an id and
# a slug; the sentence a person wrote is the story's own H1, and it is read from
# there rather than copied into the entry where it could disagree.
plan::record::title_of() { # title_of <story file> <fallback>
  local title=""
  [ ! -f "$1" ] || title="$(sed -n 's/^# //p' "$1" | head -n 1)"
  [ -n "$title" ] || {
    printf '%s\n' "$2"
    return 0
  }
  # `003 — Share the Record Parser` is the shape the heading gate fixes, and the
  # id in front of it is already the first column of any line that names it.
  printf '%s\n' "${title#[0-9][0-9][0-9] — }"
}

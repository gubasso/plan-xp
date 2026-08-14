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

# The same five lanes in the order the record ranks them, which is not the order
# they are read in. Position within a lane is priority, and todo outranks
# backlog — so an order that fell back on scan order would put the least urgent
# lane first and call it the record's own answer.
PLAN_RECORD_RANKED_LANES=(doing todo backlog review closed)

# The record model, keyed by id, and the id order in file order per lane. A
# caller reads these after a scan. A blocking edge lives in a document rather
# than in a lane file, so BLOCKED_OF is filled by the question scan below; both
# scans run before any consumer asks what is eligible.
declare -A LANE_OF SLUG_OF TYPE_OF POINTS_OF NEEDS_OF EPIC_OF SUMMARY_OF
declare -A OUTCOME_OF CLOSED_OF SUCC_OF LINE_OF INDEX_OF BLOCKED_OF POSITION_OF
ALL_IDS=()

# One entry per `Blocks:` line, as `<line>US<space-separated ids>`, in file
# order. The scan fills it and judges none of it: whether a line naming no id is
# a failure or a note is the caller's question, and the caller needs the parse
# either way.
QUESTION_BLOCKS=()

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
        summary) SUMMARY_OF[$id]="$val" ;;
        note | tags) ;;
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

  # One number per entry saying where the record puts it, across the lanes and
  # within them. Every tiebreak reads this, so there is one place the reading of
  # position lives and no consumer has to reconstruct it.
  local position=0
  for lane in "${PLAN_RECORD_RANKED_LANES[@]}"; do
    while read -r id; do
      [ -n "$id" ] || continue
      position=$((position + 1))
      POSITION_OF[$id]="$position"
    done < <(plan::record::lane_ids "$lane")
  done
}

# The second edge kind. A question names the stories it blocks on one line, and
# the ids it names are the whole of what this reads: whether a line naming none
# is a defect, whether an id in no lane is a defect, and whether a question that
# blocks only closed stories is stale are all judgments, and they stay with the
# caller that knows which of the three classes it is reporting.
plan::record::scan_questions() { # scan_questions <questions file>
  local file="$1" ln raw ids id
  QUESTION_BLOCKS=()
  [ -f "$file" ] || return 0

  while IFS=: read -r ln raw; do
    ids="$(printf '%s' "$raw" \
      | sed 's/^[[:space:]]*Blocks:[[:space:]]*//; s/[[:space:]]*—.*$//' \
      | tr ',' '\n' | tr -d ' ' | grep -v '^$' || true)"
    ids="$(printf '%s' "$ids" | tr '\n' ' ')"
    QUESTION_BLOCKS+=("$ln"$'\037'"${ids% }")
    for id in $ids; do
      [ -n "${LANE_OF[$id]:-}" ] || continue
      BLOCKED_OF[$id]=1
    done
  done < <(grep -n '^[[:space:]]*Blocks:' "$file" || true)
}

# The filename agreement, in the one direction a consumer needs it. The other
# direction — a file with no entry — is a defect only a gate cares about, and it
# reads the directory rather than an id.
plan::record::story_path() { # story_path <zone dir> <id>
  printf '%s/stories/%s-%s.md\n' "$1" "$2" "${SLUG_OF[$2]:-}"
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

# Kahn's algorithm over the needs edges, emitting one id per line. Among the
# entries the edges leave free, the one earliest in the record goes first: an
# order that reached for anything else — kinship, points, lane — would be
# priority, and priority is a person's to state.
#
# A cycle is reported through the sink and the ids in it are withheld, because an
# order that silently omitted them would read as a complete answer.
plan::record::topo_order() { # topo_order <sink> -> ids, one per line
  local sink="$1" id need other pick remaining
  local -A indegree=() removed=()

  for id in "${ALL_IDS[@]}"; do indegree[$id]=0; done
  for id in "${ALL_IDS[@]}"; do
    for need in ${NEEDS_OF[$id]:-}; do
      [ -n "${LANE_OF[$need]:-}" ] && [ "$need" != "$id" ] || continue
      indegree[$id]=$((indegree[$id] + 1))
    done
  done

  remaining=${#ALL_IDS[@]}
  while [ "$remaining" -gt 0 ]; do
    pick=""
    for id in "${ALL_IDS[@]}"; do
      [ -z "${removed[$id]:-}" ] || continue
      [ "${indegree[$id]}" -eq 0 ] || continue
      [ -z "$pick" ] || [ "${POSITION_OF[$id]}" -lt "${POSITION_OF[$pick]}" ] || continue
      pick="$id"
    done
    [ -n "$pick" ] || break

    removed[$pick]=1
    remaining=$((remaining - 1))
    printf '%s\n' "$pick"
    for other in "${ALL_IDS[@]}"; do
      [ -z "${removed[$other]:-}" ] || continue
      for need in ${NEEDS_OF[$other]:-}; do
        [ "$need" = "$pick" ] && indegree[$other]=$((indegree[$other] - 1))
      done
    done
  done

  [ "$remaining" -eq 0 ] && return 0
  local cycle=""
  for id in "${ALL_IDS[@]}"; do [ -n "${removed[$id]:-}" ] || cycle="$cycle $id"; done
  "$sink" "record" "dependency cycle among:$cycle"
  return 1
}

# The antichain: everything startable right now, in record order. It is what a
# plan groups under `eligible`, and R1 is the claim that todo.yml's head is in it.
plan::record::eligible_ids() { # eligible_ids -> ids, one per line
  local id
  for id in "${ALL_IDS[@]}"; do
    plan::record::is_closed "$id" && continue
    plan::record::eligible "$id" && printf '%s\n' "$id"
  done
  return 0
}

# The transition journal: one append-only stream per entry, at
# <zone>/journal/<id>.tsv, three tab-separated fields per line — the instant, the
# lane left, the lane entered. The id is the filename, so it is never written
# twice, for the same reason an entry carries no `status`.
#
# The parse lives here and the judgment stays with the caller: what a malformed
# line means is a gate's question, and every reader needs the parse either way.
declare -A JOURNAL_LAST_OF JOURNAL_COUNT_OF

plan::record::journal_path() { # journal_path <zone dir> <id>
  printf '%s/journal/%s.tsv\n' "$1" "$2"
}

# Every event of one entry, as `<at>US<from>US<to>`, in file order. A line this
# cannot read is emitted as `!malformed` with the raw text, so the caller can
# report it against a location rather than discovering a gap.
plan::record::journal_events() { # journal_events <zone dir> <id>
  local file
  file="$(plan::record::journal_path "$1" "$2")"
  [ -f "$file" ] || return 0
  awk -F'\t' '
    { printf "%d\037", NR }
    NF != 3 || $1 == "" || $2 == "" || $3 == "" { printf "!malformed\037\037%s\n", $0; next }
    { printf "%s\037%s\037%s\n", $1, $2, $3 }
  ' "$file"
}

# The whole journal directory, filling the lane an entry's last event names and
# how many events it carries. An entry with no file has neither, which is the
# honest representation of an entry that has never moved.
plan::record::scan_journal() { # scan_journal <zone dir>
  local dir="$1/journal" file id at to count last
  JOURNAL_LAST_OF=()
  JOURNAL_COUNT_OF=()
  [ -d "$dir" ] || return 0

  while IFS= read -r file; do
    id="$(basename "$file" .tsv)"
    count=0
    last=""
    # Only the instant and the lane entered matter here; the lane left is read by
    # the caller that judges the line, not by the summary this builds.
    while IFS=$'\037' read -r _ at _ to; do
      count=$((count + 1))
      [ "$at" = '!malformed' ] || last="$to"
    done < <(plan::record::journal_events "$1" "$id")
    # shellcheck disable=SC2034  # the model is read by this file's consumers
    JOURNAL_COUNT_OF[$id]="$count"
    # shellcheck disable=SC2034  # the model is read by this file's consumers
    [ -z "$last" ] || JOURNAL_LAST_OF[$id]="$last"
  done < <(find "$dir" -maxdepth 1 -type f -name '*.tsv' | sort)
}

plan::record::journal_ids() { # journal_ids <zone dir>
  local dir="$1/journal" file
  [ -d "$dir" ] || return 0
  while IFS= read -r file; do
    basename "$file" .tsv
  done < <(find "$dir" -maxdepth 1 -type f -name '*.tsv' | sort)
}

# The epic documents, by id, in id order. An epic exists because a document does;
# an entry carrying an id no document claims is a defect for the gate to name,
# not a row for a view to invent.
plan::record::epic_ids() { # epic_ids <zone dir> -> ids, one per line
  local dir="$1/epics" file base
  [ -d "$dir" ] || return 0
  while IFS= read -r file; do
    base="$(basename "$file" .md)"
    printf '%s\n' "${base%%-*}"
  done < <(find "$dir" -maxdepth 1 -type f -name '*.md' | sort)
}

plan::record::epic_slug() { # epic_slug <zone dir> <epic id>
  local file base
  file="$(find "$1/epics" -maxdepth 1 -type f -name "$2-*.md" 2>/dev/null | head -n 1)"
  [ -n "$file" ] || return 0
  base="$(basename "$file" .md)"
  printf '%s\n' "${base#*-}"
}

# Membership, searched from the entries. It runs one way by design: the document
# holds no list, so nothing can disagree with this answer.
plan::record::epic_members() { # epic_members <epic id> -> ids, one per line
  local id
  for id in "${ALL_IDS[@]}"; do
    [ "${EPIC_OF[$id]:-}" = "$1" ] && printf '%s\n' "$id"
  done
  return 0
}

# The progress arithmetic, in one place, because every view of it must agree.
# `done` delivers. `cut` counts in the denominator alone — the work was scoped
# and then dropped, so the total is what was promised and the numerator is what
# arrived. `reshaped` counts through its successor, so re-scoped work is neither
# counted twice nor lost.
#
# Emits `<closed points> <total points> <open count>`.
plan::record::epic_points() { # epic_points <epic id...> or ids on stdin
  local id closed=0 total=0 open=0 succ
  while read -r id; do
    [ -n "$id" ] || continue
    total=$((total + ${POINTS_OF[$id]:-0}))
    plan::record::is_closed "$id" || {
      open=$((open + 1))
      continue
    }
    case "${OUTCOME_OF[$id]:-}" in
      done) closed=$((closed + ${POINTS_OF[$id]:-0})) ;;
      cut) ;;
      reshaped)
        # Through the successor, and only when it delivered. A chain longer than
        # one link has no defined reading, so this follows exactly one and lets a
        # longer chain report the part it can stand behind.
        succ="${SUCC_OF[$id]:-}"
        [ -n "$succ" ] && [ "${OUTCOME_OF[$succ]:-}" = 'done' ] \
          && closed=$((closed + ${POINTS_OF[$id]:-0}))
        ;;
    esac
  done
  printf '%s %s %s\n' "$closed" "$total" "$open"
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

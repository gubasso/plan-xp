# shellcheck shell=bash
: 'desc: plan move — perform a lane transition and record that it happened'

# The three-file edit becomes one act. Every check runs before the first byte is
# written, so the verb either performs the whole transition — both lane files,
# the journal, and the repair — or it writes nothing and says which check stopped
# it. There is no half-move to recover from.
#
# The caller names the destination and this verb never chooses one. ADR-0004's
# rule that lane membership is a human decision is about the tool, not about the
# flag it is reached by.
#
# The entry's block travels unchanged: original lines are relocated and no YAML
# is re-serialised, so a comment, a `note`, and a blank line survive. That is the
# property that keeps the resulting diff reviewable.

PLAN_MOVE_ID=""
PLAN_MOVE_TO=""
PLAN_MOVE_OUTCOME=""
PLAN_MOVE_SUCCEEDED_BY=""
PLAN_MOVE_CLOSED=""
PLAN_MOVE_DRY_RUN=0
PLAN_MOVE_NO_COMMIT=0

plan::cmd::move() { # move <id> --to <lane> [flags] [<plan-dir>]
  local zone=""
  plan::move::reset
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --to)
        PLAN_MOVE_TO="${2:-}"
        [ -n "$PLAN_MOVE_TO" ] || plan::helpers::die -c 2 "move: --to needs a lane"
        shift 2
        ;;
      --outcome)
        PLAN_MOVE_OUTCOME="${2:-}"
        [ -n "$PLAN_MOVE_OUTCOME" ] || plan::helpers::die -c 2 "move: --outcome needs a value"
        shift 2
        ;;
      --succeeded-by)
        PLAN_MOVE_SUCCEEDED_BY="${2:-}"
        [ -n "$PLAN_MOVE_SUCCEEDED_BY" ] || plan::helpers::die -c 2 "move: --succeeded-by needs an id"
        shift 2
        ;;
      --closed)
        PLAN_MOVE_CLOSED="${2:-}"
        [ -n "$PLAN_MOVE_CLOSED" ] || plan::helpers::die -c 2 "move: --closed needs a date"
        shift 2
        ;;
      --dry-run)
        PLAN_MOVE_DRY_RUN=1
        shift
        ;;
      --no-commit)
        PLAN_MOVE_NO_COMMIT=1
        shift
        ;;
      --help)
        plan::cmd::move::usage
        return 0
        ;;
      --*) plan::helpers::die -c 2 "move: unknown option $1" ;;
      *)
        if [ -z "$PLAN_MOVE_ID" ] && [[ $1 =~ ^[0-9]{3}$ ]]; then
          PLAN_MOVE_ID="$1"
        elif [ -z "$zone" ]; then
          zone="$1"
        else
          plan::helpers::die -c 2 "move: unexpected argument '$1'"
        fi
        shift
        ;;
    esac
  done

  [ -n "$PLAN_MOVE_ID" ] || plan::helpers::die -c 2 "move: name the entry to move, as three digits"
  [ -n "$PLAN_MOVE_TO" ] || plan::helpers::die -c 2 "move: --to names the destination lane"

  plan::core::resolve_zone "$zone"
  plan::move::preflight
  plan::move::perform
}

plan::cmd::move::usage() {
  printf 'usage: plan move <id> --to <lane> [--outcome <o>] [--succeeded-by <id>]\n'
  printf '                 [--closed <date>] [--dry-run] [PLAN_DIR]\n\n'
  printf '  --to            backlog | todo | doing | review | closed\n'
  printf '  --outcome       done | cut | reshaped; required by and only by --to closed\n'
  printf '  --succeeded-by  the entry that replaced this one; required by reshaped\n'
  printf '  --closed        the close date; defaults to today in UTC\n'
  printf '  --dry-run       report the same transition and write nothing\n'
  printf '  --no-commit     write the record and leave the commit to the caller\n'
}

plan::move::reset() {
  PLAN_MOVE_ID=""
  PLAN_MOVE_TO=""
  PLAN_MOVE_OUTCOME=""
  PLAN_MOVE_SUCCEEDED_BY=""
  PLAN_MOVE_CLOSED=""
  PLAN_MOVE_DRY_RUN=0
  PLAN_MOVE_NO_COMMIT=0
}

# Everything that can refuse the run, asked before anything is written. A refusal
# after a partial write would leave a record nobody asked for, and no way to tell
# which half of it the tool put there.
plan::move::preflight() {
  local lane_found=0 lane

  # The record as it stands. Moving inside a record that already fails would
  # produce a second defect a reader could not tell from the first.
  plan::move::lint || plan::helpers::die \
    "move: the record does not validate as it stands; fix it before moving an entry"

  plan::record::scan "$PLAN_ZONE_DIR/lanes" plan::move::note
  plan::record::scan_questions "$PLAN_ZONE_DIR/open-questions.md"

  for lane in "${PLAN_RECORD_LANES[@]}"; do
    [ "$PLAN_MOVE_TO" = "$lane" ] && lane_found=1
  done
  [ "$lane_found" -eq 1 ] || plan::helpers::die -c 2 \
    "move: '$PLAN_MOVE_TO' is not a lane (${PLAN_RECORD_LANES[*]})"

  [ -n "${LANE_OF[$PLAN_MOVE_ID]:-}" ] || plan::helpers::die -c 2 \
    "move: $PLAN_MOVE_ID is in no lane"

  # Already there is a bad invocation and not a failed check: nothing about the
  # record is wrong, and a script retrying on exit 1 would retry forever.
  [ "${LANE_OF[$PLAN_MOVE_ID]}" != "$PLAN_MOVE_TO" ] || plan::helpers::die -c 2 \
    "move: $PLAN_MOVE_ID is already in $PLAN_MOVE_TO"

  plan::move::check_reopen
  plan::move::check_closing_flags
  plan::move::check_work_lane
  plan::move::check_commit
}

# Reopening is a transition this verb does not perform. The terminal fields would
# travel into a lane whose schema forbids them, and stripping them would discard
# a close date while the journal still holds the closing event — so the two halves
# would disagree about a close that no longer exists. What reopening should mean
# has no recorded shape yet, and inventing one here would answer it by accident.
plan::move::check_reopen() {
  [ "${LANE_OF[$PLAN_MOVE_ID]}" = closed ] || return 0
  plan::helpers::die -c 2 \
    "move: $PLAN_MOVE_ID is closed, and reopening is not a transition this verb performs"
}

plan::move::check_closing_flags() {
  if [ "$PLAN_MOVE_TO" = closed ]; then
    [ -n "$PLAN_MOVE_OUTCOME" ] || plan::helpers::die -c 2 \
      "move: --to closed needs --outcome (done, cut, or reshaped)"
    case "$PLAN_MOVE_OUTCOME" in
      done | cut)
        # The schema forbids the field unless the outcome is reshaped, so
        # accepting it here would write an entry the schema rejects.
        [ -z "$PLAN_MOVE_SUCCEEDED_BY" ] || plan::helpers::die -c 2 \
          "move: --succeeded-by belongs to --outcome reshaped, not to $PLAN_MOVE_OUTCOME"
        ;;
      reshaped)
        [ -n "$PLAN_MOVE_SUCCEEDED_BY" ] || plan::helpers::die -c 2 \
          "move: --outcome reshaped needs --succeeded-by <id>"
        [ -n "${LANE_OF[$PLAN_MOVE_SUCCEEDED_BY]:-}" ] || plan::helpers::die \
          "move: --succeeded-by $PLAN_MOVE_SUCCEEDED_BY, which is in no lane"
        ;;
      *) plan::helpers::die -c 2 \
        "move: --outcome must be done, cut, or reshaped, not '$PLAN_MOVE_OUTCOME'" ;;
    esac
    # Today in UTC, so the field and the event this run appends cannot disagree
    # about the day it happened.
    PLAN_MOVE_CLOSED="${PLAN_MOVE_CLOSED:-$(date -u +%Y-%m-%d)}"
  else
    [ -z "$PLAN_MOVE_OUTCOME" ] || plan::helpers::die -c 2 \
      "move: --outcome belongs to --to closed, not to $PLAN_MOVE_TO"
    [ -z "$PLAN_MOVE_SUCCEEDED_BY" ] || plan::helpers::die -c 2 \
      "move: --succeeded-by belongs to --to closed, not to $PLAN_MOVE_TO"
    [ -z "$PLAN_MOVE_CLOSED" ] || plan::helpers::die -c 2 \
      "move: --closed belongs to --to closed, not to $PLAN_MOVE_TO"
  fi
}

# The work lanes carry the eligibility rule, and it is a check the record makes
# rather than a preference: an entry cannot be worked while something it needs is
# open, and the linter would reject the result anyway.
plan::move::check_work_lane() {
  local need
  case "$PLAN_MOVE_TO" in
    doing | review) ;;
    *) return 0 ;;
  esac

  for need in ${NEEDS_OF[$PLAN_MOVE_ID]:-}; do
    plan::record::is_closed "$need" || plan::helpers::die \
      "move: $PLAN_MOVE_ID needs $need, which is not closed"
  done
  [ -z "${BLOCKED_OF[$PLAN_MOVE_ID]:-}" ] || plan::helpers::die \
    "move: $PLAN_MOVE_ID is blocked by an open question"
}

plan::move::note() { # note <location> <message>
  plan::helpers::warn "$1: $2"
}

plan::move::lint() {
  local checker="$PLAN_XP_LIBEXEC_ROOT/plan-lint"
  [ -x "$checker" ] || plan::helpers::die \
    "no plan-lint beside $PLAN_XP_LIBEXEC_ROOT; the record was not checked"
  "$checker" "$PLAN_ZONE_DIR" >/dev/null
}

plan::move::perform() {
  local from="${LANE_OF[$PLAN_MOVE_ID]}"
  local lanes="$PLAN_ZONE_DIR/lanes"
  local rel="${PLAN_ZONE_DIR#"$PLAN_PROJECT_ROOT/"}"

  plan::move::report "$rel/lanes/$from.yml" "-1 entry"
  plan::move::report "$rel/lanes/$PLAN_MOVE_TO.yml" "+1 entry"
  plan::move::report "$rel/journal/$PLAN_MOVE_ID.tsv" \
    "+1 event  $from -> $PLAN_MOVE_TO"

  [ "$PLAN_MOVE_DRY_RUN" -eq 0 ] || {
    plan::helpers::warn "dry run: nothing was written"
    return 0
  }

  # Every byte this transition writes is prepared before any of it is installed,
  # so a failure while preparing leaves the record exactly as it was.
  plan::move::relocate "$lanes/$from.yml" "$lanes/$PLAN_MOVE_TO.yml"
  plan::move::prepare_event "$from"
  plan::move::install_lanes "$lanes/$from.yml" "$lanes/$PLAN_MOVE_TO.yml"
  plan::move::install_event

  # Last, and through the same repair every other caller reaches, so the
  # guarantees it carries are unchanged by being invoked from here. A repair that
  # fails is reported: saying "ranking repaired" regardless would tell a reader
  # the one thing they cannot check by eye.
  if "$PLAN_XP_LIBEXEC_ROOT/plan-lint" --rank-fix "$PLAN_ZONE_DIR" >/dev/null 2>&1; then
    plan::move::report "$rel/lanes" "ranking repaired"
  else
    plan::helpers::warn "move: the transition landed but the rank repair did not run cleanly; run plan validate"
  fi

  plan::move::commit "$from"
}

plan::move::report() { # report <path> <what>
  printf '%-42s %s\n' "$1" "$2"
}

# Both lane files are built whole, in temporaries, before either replaces the
# file it derives from. The header's claim is that the whole transition happens
# or none of it does, and an order that rewrote the source first would delete the
# entry outright if anything after it failed — which is worse than not moving.
#
# The block travels line for line and no YAML is re-serialised, so a comment, a
# `note`, and a blank line survive. Closing adds the terminal fields at the end
# of the block, which is where the schema puts them and where a reader of the
# diff expects them.
plan::move::relocate() { # relocate <source file> <destination file>
  local source="$1" destination="$2" line current="" block=""
  local -a kept=()

  while IFS= read -r line || [ -n "$line" ]; do
    if [[ $line =~ ^[[:space:]]*-[[:space:]]+id:[[:space:]]*[\"\']?([0-9]{3}) ]]; then
      current="${BASH_REMATCH[1]}"
    fi
    if [ "$current" = "$PLAN_MOVE_ID" ]; then
      block+="$line"$'\n'
    else
      kept+=("$line")
    fi
  done <"$source"

  if [ "$PLAN_MOVE_TO" = closed ]; then
    block="${block%$'\n'}"$'\n'
    block+="    outcome: $PLAN_MOVE_OUTCOME"$'\n'
    block+="    closed: \"$PLAN_MOVE_CLOSED\""$'\n'
    [ -z "$PLAN_MOVE_SUCCEEDED_BY" ] \
      || block+="    succeeded_by: \"$PLAN_MOVE_SUCCEEDED_BY\""$'\n'
  fi

  # A lane the last entry just left declares an empty sequence, not a bare key:
  # `stories:` with nothing under it parses as null, and the schema rejects it.
  # The lane file's shape is fixed whether or not the lane holds anything.
  local remaining=0 out
  for line in ${kept[@]+"${kept[@]}"}; do
    [[ $line =~ ^[[:space:]]*-[[:space:]]+id: ]] && remaining=1
  done

  PLAN_MOVE_TMP_SOURCE="$(mktemp "${source}.move.XXXXXX")"
  for line in ${kept[@]+"${kept[@]}"}; do
    out="$line"
    [ "$remaining" -eq 1 ] || [ "$line" != 'stories:' ] || out='stories: []'
    printf '%s\n' "$out"
  done >"$PLAN_MOVE_TMP_SOURCE"
  # A trailing blank line the departing block left behind is not content, and
  # keeping it would grow the file by one line on every move out.
  while [ -s "$PLAN_MOVE_TMP_SOURCE" ] \
    && [ -z "$(tail -n 1 "$PLAN_MOVE_TMP_SOURCE")" ]; do
    truncate -s -1 "$PLAN_MOVE_TMP_SOURCE"
  done

  # closed.yml is an append-only log ordered by close date, so a new entry goes
  # at the end; every other lane is ranked, and the repair settles the position.
  # The blank line before the block is the separator every other entry carries.
  local target_had_entries=0
  grep -q '^[[:space:]]*-[[:space:]]\+id:' "$destination" && target_had_entries=1

  PLAN_MOVE_TMP_DEST="$(mktemp "${destination}.move.XXXXXX")"
  if [ "$target_had_entries" -eq 1 ]; then
    cat "$destination" >"$PLAN_MOVE_TMP_DEST"
    printf '\n' >>"$PLAN_MOVE_TMP_DEST"
  else
    # The destination was empty, so its `stories: []` becomes a real sequence.
    sed 's/^stories: \[\]$/stories:/' "$destination" >"$PLAN_MOVE_TMP_DEST"
    printf '\n' >>"$PLAN_MOVE_TMP_DEST"
  fi
  printf '%s' "$block" >>"$PLAN_MOVE_TMP_DEST"
}

# The two files, put in place once both are complete. A rename cannot half
# happen, so the only window left is between the two — and both files exist and
# are well-formed throughout it, which is what a lane rewritten in place could
# not promise.
plan::move::install_lanes() { # install_lanes <source file> <destination file>
  mv "$PLAN_MOVE_TMP_SOURCE" "$1"
  PLAN_MOVE_TMP_SOURCE=""
  mv "$PLAN_MOVE_TMP_DEST" "$2"
  PLAN_MOVE_TMP_DEST=""
}

# The directory and the line, both readied before either lane file is replaced.
# mkdir is the step that can fail on a journal path that is not a directory, and
# discovering that after both lanes were rewritten is exactly the half-move this
# ordering exists to prevent.
PLAN_MOVE_EVENT=""
plan::move::prepare_event() { # prepare_event <from lane>
  local dir="$PLAN_ZONE_DIR/journal"
  mkdir -p "$dir" || plan::helpers::die \
    "move: cannot create $dir; the record was not changed"
  [ -w "$dir" ] || plan::helpers::die \
    "move: $dir is not writable; the record was not changed"
  PLAN_MOVE_EVENT="$(printf '%s\t%s\t%s' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" "$PLAN_MOVE_TO")"
}

# The file is created on an entry's first transition, which is why an entry that
# never moved has no file rather than an empty one.
plan::move::install_event() {
  printf '%s\n' "$PLAN_MOVE_EVENT" \
    >>"$PLAN_ZONE_DIR/journal/$PLAN_MOVE_ID.tsv"
}

# Whatever is still unplaced when the shell leaves. A temporary that reached its
# destination has already been cleared, so this removes only work in progress.
PLAN_MOVE_TMP_SOURCE=""
PLAN_MOVE_TMP_DEST=""
plan::move::drop_tmp() {
  [ -z "$PLAN_MOVE_TMP_SOURCE" ] || rm -f -- "$PLAN_MOVE_TMP_SOURCE"
  [ -z "$PLAN_MOVE_TMP_DEST" ] || rm -f -- "$PLAN_MOVE_TMP_DEST"
  PLAN_MOVE_TMP_SOURCE=""
  PLAN_MOVE_TMP_DEST=""
}
trap plan::move::drop_tmp EXIT INT TERM

# The commit is opt-in and its absence is not a default: without a `commit` block
# the record is written, what was written is reported, and nothing is committed.
# A project's history is the project's, and ADR-0025 carries the argument.
PLAN_MOVE_COMMIT_TYPE=""
PLAN_MOVE_COMMIT_SCOPE=""

plan::move::commit_configured() {
  local config="$PLAN_PROJECT_ROOT/$PLAN_RECORD_CONFIG_NAME"
  PLAN_MOVE_COMMIT_TYPE="$(plan::record::config_value "$config" commit.type)"
  PLAN_MOVE_COMMIT_SCOPE="$(plan::record::config_value "$config" commit.scope)"
  [ -n "$PLAN_MOVE_COMMIT_TYPE" ] || [ -n "$PLAN_MOVE_COMMIT_SCOPE" ]
}

# Refused before the write, for the same reason every other check is: a record
# written and then not committed is a state the caller did not ask for and has to
# reason about afterwards.
plan::move::check_commit() {
  [ "$PLAN_MOVE_NO_COMMIT" -eq 0 ] || return 0
  plan::move::commit_configured || return 0

  # Both keys or neither. The schema says so too, and saying it here means a
  # project without a schema runner still gets the refusal rather than a commit
  # message with an empty scope.
  [ -n "$PLAN_MOVE_COMMIT_TYPE" ] && [ -n "$PLAN_MOVE_COMMIT_SCOPE" ] \
    || plan::helpers::die "move: the commit block needs both type and scope"

  git -C "$PLAN_PROJECT_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    || plan::helpers::die \
      "move: a commit block is configured but $PLAN_PROJECT_ROOT is not a git work tree"

  local git_dir
  git_dir="$(git -C "$PLAN_PROJECT_ROOT" rev-parse --git-dir 2>/dev/null)"
  local state
  for state in MERGE_HEAD REBASE_HEAD CHERRY_PICK_HEAD; do
    [ ! -e "$PLAN_PROJECT_ROOT/$git_dir/$state" ] || plan::helpers::die \
      "move: a $state is in progress; finish it before moving an entry"
  done

  # Edits already sitting on the paths this transition will write would ride
  # along in a commit whose message describes only the transition. `git add`
  # records the whole file rather than this run's hunks, so an unstaged edit is
  # as absorbable as a staged one and both are refused before anything is
  # written.
  local path
  for path in "$(plan::move::rel "lanes/${LANE_OF[$PLAN_MOVE_ID]}.yml")" \
    "$(plan::move::rel "lanes/$PLAN_MOVE_TO.yml")" \
    "$(plan::move::rel "journal/$PLAN_MOVE_ID.tsv")"; do
    git -C "$PLAN_PROJECT_ROOT" diff --cached --quiet -- "$path" 2>/dev/null \
      || plan::helpers::die \
        "move: $path already has staged changes; commit or unstage them first"
    git -C "$PLAN_PROJECT_ROOT" diff --quiet -- "$path" 2>/dev/null \
      || plan::helpers::die \
        "move: $path already has unstaged changes; commit or discard them first"
  done
}

plan::move::rel() { # rel <path under the zone>
  printf '%s/%s\n' "${PLAN_ZONE_DIR#"$PLAN_PROJECT_ROOT/"}" "$1"
}

# One shape, fixed here rather than configured. A template would make every
# adopting project's history a different format, and the greppable line naming
# the id, the lanes, and the outcome is exactly what it would give up.
plan::move::message() { # message <from lane>
  local subject
  if [ "$PLAN_MOVE_TO" = closed ]; then
    subject="close $PLAN_MOVE_ID ${SLUG_OF[$PLAN_MOVE_ID]} as $PLAN_MOVE_OUTCOME"
  else
    subject="move $PLAN_MOVE_ID ${SLUG_OF[$PLAN_MOVE_ID]} from $1 to $PLAN_MOVE_TO"
  fi
  printf '%s(%s): %s\n' "$PLAN_MOVE_COMMIT_TYPE" "$PLAN_MOVE_COMMIT_SCOPE" "$subject"
}

plan::move::commit() { # commit <from lane>
  [ "$PLAN_MOVE_NO_COMMIT" -eq 0 ] || return 0
  plan::move::commit_configured || return 0

  local -a paths=()
  paths+=("$(plan::move::rel "lanes/$1.yml")")
  paths+=("$(plan::move::rel "lanes/$PLAN_MOVE_TO.yml")")
  paths+=("$(plan::move::rel "journal/$PLAN_MOVE_ID.tsv")")

  # The paths this transition wrote, named explicitly, so what lands is that
  # transition regardless of what else the index happens to hold.
  git -C "$PLAN_PROJECT_ROOT" add -- "${paths[@]}" \
    || plan::helpers::die "move: the record was written but git add failed"

  # The project's own hooks run. No --no-verify: a generated message that passes
  # only by skipping verification fails the first time a person writes one.
  local message output
  message="$(plan::move::message "$1")"
  if output="$(git -C "$PLAN_PROJECT_ROOT" commit -m "$message" -- "${paths[@]}" 2>&1)"; then
    plan::move::report "$message" "committed"
  else
    # git's own diagnostic reaches the caller. A hook that refused, an identity
    # that is unset, and a signing key that failed are three different problems,
    # and "the commit was refused" tells a reader which of them to look at only
    # by making them run git again.
    printf '%s\n' "$output" >&2
    plan::helpers::die \
      "move: the record was written but the commit was refused; the paths are staged"
  fi
}

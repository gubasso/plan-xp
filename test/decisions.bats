#!/usr/bin/env bats
# The decision records themselves.
#
# `AGENTS.md` binds every record to a shape — one status, a word budget, and the
# options a decision beat — and a rule asserted in prose and not gated reads as
# verified. Every case here sweeps the whole directory rather than a named set,
# because a gate that lists the files it checks stops checking the next one
# somebody writes.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  DECISIONS="$PROJECT_DIR/docs/decisions"
  export DECISIONS
}

# Every record, the template excluded: it carries the shape rather than a
# decision, so its placeholder status is not a status.
records() { # records -> <paths, one per line>
  find "$DECISIONS" -maxdepth 1 -name 'ADR-*.md' -type f | sort
}

# Heading lines are the template's, not the author's, so the budget counts the
# prose a reader actually absorbs. Fenced blocks are excluded on the same
# reasoning: a record quoting a config is not spending words explaining itself.
body_words() { # body_words <file> -> <count>
  awk '/^```/ { fence = !fence; next } fence { next } /^#/ { next } { print }' "$1" | wc -w
}

# A record replaced or amended in part names the record that did it, and that
# reference is checked rather than trusted: a supersession pointing at nothing is
# exactly the record left to mislead that the decision discipline forbids.
@test "decisions::one_status: every record carries exactly one status, with one valid value" {
  local file count value line ref
  local -a offenders=()
  while read -r file; do
    count="$(grep -c '^## Status$' "$file")"
    [ "$count" -eq 1 ] || offenders+=("$file: $count status headings")

    while read -r line; do
      [ -n "$line" ] || continue
      case "$line" in
        Ideation | Proposed | Accepted | Implemented | Deprecated | Rejected) continue ;;
        'Superseded by ADR-'* | 'Amended by ADR-'*) ;;
        *)
          offenders+=("$file: status line '$line'")
          continue
          ;;
      esac
      ref="${line##* }"
      compgen -G "$DECISIONS/$ref-*.md" > /dev/null \
        || offenders+=("$file: '$line' names no record")
    done < <(sed -n '/^## Status$/,$p' "$file" | tail -n +2)
  done < <(records)

  printf '%s\n' "${offenders[@]+"${offenders[@]}"}"
  [ "${#offenders[@]}" -eq 0 ]
}

@test "decisions::within_budget: every record is at or below 350 words of body" {
  local file words
  local -a offenders=()
  while read -r file; do
    words="$(body_words "$file")"
    [ "$words" -le 350 ] || offenders+=("$file: $words words")
  done < <(records)

  printf '%s\n' "${offenders[@]+"${offenders[@]}"}"
  [ "${#offenders[@]}" -eq 0 ]
}

# A record naming only what was chosen leaves the next reader to rediscover the
# alternatives, which is how a settled question gets reopened.
@test "decisions::alternatives_recorded: every record names at least two considered options" {
  local file options
  local -a offenders=()
  while read -r file; do
    options="$(sed -n '/^## Considered Options$/,/^## [^C]/p' "$file" | grep -c '^- ')"
    [ "$options" -ge 2 ] || offenders+=("$file: $options options")
  done < <(records)

  printf '%s\n' "${offenders[@]+"${offenders[@]}"}"
  [ "${#offenders[@]}" -eq 0 ]
}

# The item ADR-0027 answers. An unresolved list that still names a settled
# question reads as an oversight to the next person who opens it.
@test "decisions::the_format_item_is_answered: the command surface states the format policy" {
  local surface="$PROJECT_DIR/docs/explanation/command-surface.md"

  run sed -n '/^## Unresolved$/,$p' "$surface"
  assert_success
  refute_output --partial '--json'

  run grep -F 'ADR-0027' "$surface"
  assert_success
}

# shellcheck shell=bash
: 'desc: plan validate — the record is coherent, or it is not, and why'

# Both halves of the split, reported together: the schema checks one lane file's
# own shape, and the linter checks every fact that spans two. Neither is
# reimplemented here — the linter is the proven artifact and this verb is the one
# consumer that wants its exit code and nothing else.
#
# A check that did not run is reported as skipped rather than passing silently. A
# green line covering a check nobody performed is worse than a red one.

plan::cmd::validate() { # validate [<plan-dir>]
  [ "$#" -le 1 ] || plan::helpers::die -c 2 "validate takes at most one plan directory"
  plan::core::resolve_zone "${1:-}"

  local status=0 schemas
  plan::validate::linter || status=1
  schemas="$(plan::validate::schemas)" || status=1
  [ "$status" -eq 0 ] || exit 1

  plan::validate::census
  printf '%s\n' "$schemas"
}

# The checks ship under libexec/ rather than on PATH, so the program presents one
# command and the rules still live in one file. Their absence is not a skipped
# extra: with no linter there is nothing left to validate, and saying ok would
# report a check nobody ran.
plan::validate::linter() {
  local checker="$PLAN_XP_LIBEXEC_ROOT/plan-lint"
  [ -x "$checker" ] || plan::helpers::die \
    "no plan-lint beside $PLAN_XP_LIBEXEC_ROOT; the record was not validated"
  "$checker" "$PLAN_ZONE_DIR"
}

# The schema half is optional because its runner is: the record stays readable
# without a Python runtime, which is the property that makes the method adoptable
# before a project has a toolchain. The line always names which of the two
# happened, and the checker's own output reaches stderr only when it rejects
# something.
#
# The schemas themselves are not optional. They ship beside this program the way
# the linter does, so their absence is a broken installation rather than a
# missing extra, and reporting it as a skipped check would hand a reader a green
# line for a half of the split that cannot run.
plan::validate::schemas() {
  local schema_dir="$PLAN_XP_SHARE_DIR/schema" status=0 output

  if ! command -v check-jsonschema >/dev/null 2>&1; then
    printf 'schemas: skipped — check-jsonschema not on PATH\n'
    return 0
  fi
  if [ ! -d "$schema_dir" ]; then
    plan::helpers::err "no schemas at $schema_dir; the record was not validated"
    return 1
  fi

  output="$(check-jsonschema --schemafile "$schema_dir/plan-lane.schema.json" \
    "$PLAN_ZONE_DIR"/lanes/*.yml 2>&1)" || {
    status=1
    printf '%s\n' "$output" >&2
  }
  output="$(check-jsonschema --schemafile "$schema_dir/plan-config.schema.json" \
    "$PLAN_PROJECT_ROOT/$PLAN_RECORD_CONFIG_NAME" 2>&1)" || {
    status=1
    printf '%s\n' "$output" >&2
  }

  [ "$status" -eq 0 ] || return 1
  printf 'schemas: ok\n'
}

# What the record holds, counted from the record itself. It is read through the
# same scan every other verb reads, so the number cannot disagree with what a
# board or a graph would draw from the same files.
plan::validate::census() {
  local epics=0 questions=0

  plan::record::scan "$PLAN_ZONE_DIR/lanes" plan::validate::hush
  [ ! -d "$PLAN_ZONE_DIR/epics" ] \
    || epics="$(find "$PLAN_ZONE_DIR/epics" -maxdepth 1 -type f -name '*.md' | wc -l)"
  [ ! -f "$PLAN_ZONE_DIR/open-questions.md" ] \
    || questions="$(grep -c '^## ' "$PLAN_ZONE_DIR/open-questions.md" || true)"

  printf 'ok: %s, %s, %s\n' \
    "$(plan::validate::count "${#ALL_IDS[@]}" story stories)" \
    "$(plan::validate::count "$epics" epic epics)" \
    "$(plan::validate::count "$questions" 'open question' 'open questions')"
}

# The linter has already said everything there is to say about this record, and
# saying it twice in two vocabularies would leave a reader working out whether
# the two reports name the same fact.
plan::validate::hush() { :; }

plan::validate::count() { # count <n> <singular> <plural>
  if [ "$1" -eq 1 ]; then
    printf '%s %s' "$1" "$2"
  else
    printf '%s %s' "$1" "$3"
  fi
}

# shellcheck shell=bash
: 'desc: plan init — scaffold a plan zone, creating only what is absent'

# The one verb that writes into a project it did not previously touch, so it
# carries the narrowest write rule in the program: a path is written when it does
# not exist and is otherwise reported and left alone. Every destination and every
# precondition is checked before the first byte, so a refused run leaves no
# half-zone behind and there is nothing to roll back.
#
# It supplies no path it was not given. The root is --root or the working
# directory and is never discovered, because a walk here would let the command
# write into a parent project by surprise.

PLAN_INIT_ROOT=""
PLAN_INIT_PLAN_DIR=""
PLAN_INIT_START=""
PLAN_INIT_MARKDOWNLINT=0
PLAN_INIT_PRINT_HOOKS=0
PLAN_INIT_DRY_RUN=0
PLAN_INIT_PAYLOAD=""

plan::cmd::init() { # init [flags]
  plan::init::parse_args "$@"
  plan::init::resolve_payload
  plan::init::resolve_root
  plan::init::resolve_plan_dir

  if [ "$PLAN_INIT_PRINT_HOOKS" -eq 1 ]; then
    plan::init::print_hooks
    return 0
  fi

  plan::init::preflight
  plan::init::emit
  plan::init::self_check
}

plan::init::usage() {
  cat <<'USAGE' >&2
usage: plan init [--root DIR] [--plan-dir PATH] [--iteration-start DATE]
                 [--markdownlint] [--print-hooks] [--dry-run]
USAGE
}

plan::init::parse_args() {
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --root)
        PLAN_INIT_ROOT="${2:-}"
        [ -n "$PLAN_INIT_ROOT" ] || plan::helpers::die -c 2 "init: --root needs a directory"
        shift 2
        ;;
      --plan-dir)
        PLAN_INIT_PLAN_DIR="${2:-}"
        [ -n "$PLAN_INIT_PLAN_DIR" ] || plan::helpers::die -c 2 "init: --plan-dir needs a path"
        shift 2
        ;;
      --iteration-start)
        PLAN_INIT_START="${2:-}"
        [ -n "$PLAN_INIT_START" ] || plan::helpers::die -c 2 "init: --iteration-start needs a date"
        shift 2
        ;;
      --markdownlint)
        PLAN_INIT_MARKDOWNLINT=1
        shift
        ;;
      --print-hooks)
        PLAN_INIT_PRINT_HOOKS=1
        shift
        ;;
      --dry-run)
        PLAN_INIT_DRY_RUN=1
        shift
        ;;
      -h | --help)
        plan::init::usage
        exit 0
        ;;
      *)
        plan::init::usage
        plan::helpers::die -c 2 "init: unknown argument '$1'"
        ;;
    esac
  done
}

# The payload is the shipped data, and its absence is a broken installation
# rather than a bad invocation, so it is a failed check and not a usage error.
plan::init::resolve_payload() {
  PLAN_INIT_PAYLOAD="$PLAN_XP_SHARE_DIR/init"
  [ -d "$PLAN_INIT_PAYLOAD" ] \
    || plan::helpers::die "init: no scaffold payload at $PLAN_INIT_PAYLOAD"
}

plan::init::resolve_root() {
  PLAN_INIT_ROOT="${PLAN_INIT_ROOT:-$PWD}"
  [ -d "$PLAN_INIT_ROOT" ] \
    || plan::helpers::die -c 2 "init: --root is not a directory: $PLAN_INIT_ROOT"
}

# The charter's no-go bars a default, not a question. A terminal can be asked; a
# pipe cannot, and inventing a value for it would be the tool asserting a layout
# on a project's behalf. So the answer comes from the flag, from a person, or
# from nowhere — and nowhere is a usage error, because nothing was named.
plan::init::resolve_plan_dir() {
  if [ -z "$PLAN_INIT_PLAN_DIR" ]; then
    [ -t 0 ] || plan::helpers::die -c 2 \
      "init: no plan directory given and stdin is not a terminal; pass --plan-dir <path>"
    while [ -z "$PLAN_INIT_PLAN_DIR" ]; do
      printf 'Where should the plan zone live, relative to %s? (for example docs/plan) ' \
        "$PLAN_INIT_ROOT" >&2
      IFS= read -r PLAN_INIT_PLAN_DIR || PLAN_INIT_PLAN_DIR=""
      PLAN_INIT_PLAN_DIR="${PLAN_INIT_PLAN_DIR#"${PLAN_INIT_PLAN_DIR%%[![:space:]]*}"}"
      PLAN_INIT_PLAN_DIR="${PLAN_INIT_PLAN_DIR%"${PLAN_INIT_PLAN_DIR##*[![:space:]]}"}"
    done
  fi

  PLAN_INIT_PLAN_DIR="${PLAN_INIT_PLAN_DIR%/}"
  case "$PLAN_INIT_PLAN_DIR" in
    /*) plan::helpers::die -c 2 \
      "init: --plan-dir must be relative to the project root: $PLAN_INIT_PLAN_DIR" ;;
    . | .. | ./* | ../* | */./* | */../* | */. | */..)
      plan::helpers::die -c 2 \
        "init: --plan-dir must carry no '.' or '..' segment: $PLAN_INIT_PLAN_DIR"
      ;;
  esac

  # The two values this command writes into .plan-xp.yml are the two the config
  # schema constrains, so they are checked against that grammar here. The
  # self-check does not cover it — the linter owns field presence and the
  # directory agreement, not field shape — so without this the command reports a
  # scaffold as ok while having emitted a config the shipped schema rejects.
  [[ $PLAN_INIT_PLAN_DIR =~ ^[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)*$ ]] \
    || plan::helpers::die -c 2 \
      "init: --plan-dir segments accept only letters, digits, '_', '.', and '-': $PLAN_INIT_PLAN_DIR"

  [ -z "$PLAN_INIT_START" ] || plan::init::check_date "$PLAN_INIT_START"
}

# A calendar date, not merely something date-shaped: `date -d` settles the month
# lengths and the leap years, and the round trip is what rejects a value it
# silently normalises.
plan::init::check_date() { # check_date <value>
  [[ $1 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] \
    && [ "$(date -d "$1" +%Y-%m-%d 2>/dev/null)" = "$1" ] \
    || plan::helpers::die -c 2 \
      "init: --iteration-start must be a calendar date as YYYY-MM-DD: $1"
}

# Every file the scaffold lands in the zone, discovered rather than enumerated, so
# a payload that gains a member gains it here too. The top-level documents and the
# five lane files are what a zone holds; the config goes to the root, the
# templates are copied by a person, and the hook fragment is printed.
plan::init::zone_sources() {
  local file
  for file in "$PLAN_INIT_PAYLOAD"/*.md; do
    [ -e "$file" ] || continue
    printf '%s\n' "${file#"$PLAN_INIT_PAYLOAD/"}"
  done
  for file in "$PLAN_INIT_PAYLOAD"/lanes/*.yml; do
    [ -e "$file" ] || continue
    printf 'lanes/%s\n' "$(basename "$file")"
  done
}

plan::init::config_path() { printf '%s/.plan-xp.yml\n' "$PLAN_INIT_ROOT"; }
plan::init::zone_path() { printf '%s/%s\n' "$PLAN_INIT_ROOT" "$PLAN_INIT_PLAN_DIR"; }

# Read one scalar out of an existing root config, in the same flat subset the
# linter parses. Only plan_dir is ever read, and only to refuse a disagreement.
plan::init::config_plan_dir() {
  local file
  file="$(plan::init::config_path)"
  [ -f "$file" ] || return 0
  sed -n 's/^plan_dir:[[:space:]]*//p' "$file" \
    | head -n 1 | tr -d '"'\''' | tr -d '[:space:]'
}

# Everything that can refuse the run, asked before anything is written. A refusal
# after a partial write would leave a zone nobody asked for and no way to tell
# which half of it the tool put there.
plan::init::preflight() {
  local zone declared path failed=0
  zone="$(plan::init::zone_path)"

  declared="$(plan::init::config_plan_dir)"
  if [ -n "$declared" ] && [ "$declared" != "$PLAN_INIT_PLAN_DIR" ]; then
    plan::helpers::err \
      "init: $(plan::init::config_path) already declares plan_dir '$declared', not '$PLAN_INIT_PLAN_DIR'"
    failed=1
  fi

  # Every directory this run will create, asked here rather than at the moment
  # each one is needed. The shape configs are among them: reaching them only in
  # emit would put a knowable refusal after the whole zone was already written.
  local -a directories=("$zone" "$zone/lanes" "$zone/stories")
  [ "$PLAN_INIT_MARKDOWNLINT" -eq 0 ] \
    || directories+=("$PLAN_INIT_ROOT/.markdownlint")

  # A destination occupied by a file where a directory belongs cannot be filled
  # in, and create-only forbids removing it. A symlink is refused even when it
  # resolves to a directory, because where it points is not this command's to
  # decide and following it would write outside the root it was given.
  for path in "${directories[@]}"; do
    if [ -L "$path" ]; then
      plan::helpers::err "init: $path is a symlink; init writes only paths it creates"
      failed=1
    elif [ -e "$path" ] && [ ! -d "$path" ]; then
      plan::helpers::err "init: $path exists and is not a directory"
      failed=1
    fi
  done

  if [ "$PLAN_INIT_MARKDOWNLINT" -eq 1 ]; then
    plan::init::check_md043 || failed=1
  fi

  [ "$failed" -eq 0 ] || exit 1
}

# The two shape configs are gates only if MD043 is not already set by a config the
# host discovers first, which would silently replace the headings array with the
# host's own. A shape config that cannot win is a gate that is not one, so this is
# a refusal rather than a warning.
#
# Every name markdownlint-cli2 discovers, not the common few: a host whose MD043
# sits in a name this list omits passes the check and then overrides the shipped
# shape anyway, which is the exact outcome the refusal exists to prevent.
plan::init::check_md043() {
  local file name
  for name in .markdownlint.yaml .markdownlint.yml \
    .markdownlint.json .markdownlint.jsonc \
    .markdownlint.js .markdownlint.cjs .markdownlint.mjs \
    .markdownlint-cli2.yaml .markdownlint-cli2.jsonc \
    .markdownlint-cli2.cjs .markdownlint-cli2.mjs; do
    file="$PLAN_INIT_ROOT/$name"
    [ -f "$file" ] || continue
    if grep -q 'MD043\|"headings"' "$file"; then
      plan::helpers::err \
        "init: $file already sets MD043; the shipped shape configs would not be the gate"
      return 1
    fi
  done
}

# `wrote` and `exists` are the whole vocabulary, one line per path. A create-only
# writer's report is which of the two happened to each destination, and grouping
# paths to shorten it would hide exactly that. Under --dry-run the verb changes
# too: reporting `wrote` for a path nothing touched is the one thing this mode
# must not say.
plan::init::report() { # report <verb> <path>
  local verb="$1"
  [ "$PLAN_INIT_DRY_RUN" -eq 0 ] || [ "$verb" != wrote ] || verb="would"
  printf '%-7s %s\n' "$verb" "$2"
}

plan::init::mkdir() { # mkdir <absolute path> <reported path>
  if [ -d "$1" ]; then
    plan::init::report exists "$2/"
    return 0
  fi
  plan::init::report wrote "$2/"
  [ "$PLAN_INIT_DRY_RUN" -eq 1 ] || mkdir -p -- "$1"
}

# Two substitutions happen on the way out.
#
# The modelines are stripped rather than rewritten. `$schema` in the payload is a
# path relative to share/init/ and resolves to nothing once the file lands
# somewhere else, and the correct replacement is per-machine — so the file loses
# the line and the run prints where the schemas actually are.
#
# The gate placeholders are filled from what this build actually carries. The
# method document lands in someone else's repository and cannot be swept later, so
# it must never name a command their installation does not have.
#
# A symlink counts as occupied whether or not it resolves. `-e` alone answers for
# the target, so a dangling link reads as absent while the redirection below
# follows it and creates whatever it points at — which is how a create-only
# writer ends up writing a file it did not create, at a path outside the root.
plan::init::copy() { # copy <source> <destination> <reported path>
  if [ -e "$2" ] || [ -L "$2" ]; then
    plan::init::report exists "$3"
    return 0
  fi
  plan::init::report wrote "$3"
  [ "$PLAN_INIT_DRY_RUN" -eq 1 ] && return 0
  # awk rather than sed: a substitution value may carry any character, and every
  # sed delimiter is one a shell command can contain. A replacement here is a
  # literal, so nothing in it can be read as syntax.
  awk -v validate="$(plan::init::gate validate)" \
    -v fix="$(plan::init::gate fix)" \
    -v epic="$(plan::init::gate_epic)" \
    -v epic_json="$(plan::init::gate_epic_json)" \
    -v move="$(plan::init::gate_move)" '
    function put(line, token, value,   at) {
      while ((at = index(line, token)) > 0)
        line = substr(line, 1, at - 1) value substr(line, at + length(token))
      return line
    }
    /^# yaml-language-server:/ { next }
    {
      $0 = put($0, "<GATE_VALIDATE>", validate)
      $0 = put($0, "<GATE_FIX>", fix)
      $0 = put($0, "<GATE_EPIC>", epic)
      $0 = put($0, "<GATE_EPIC_JSON>", epic_json)
      $0 = put($0, "<GATE_MOVE>", move)
      print
    }
  ' "$1" >"$2"
}

# The gate commands, named by what this build ships rather than by what the
# documentation says. The placeholder is what keeps an already-emitted document
# from having to be edited when a capability changes the name it is reached by.
#
# A verb this build does not carry is not written into somebody else's repository
# as though it did: the emitted line says so, and the reader gets a name they can
# check rather than one that fails when they run it.
plan::init::gate() { # gate <validate|fix>
  local zone="$PLAN_INIT_PLAN_DIR"
  if plan::loader::has "$1"; then
    printf 'plan %s %s\n' "$1" "$zone"
  else
    printf '(no %s verb in this build)\n' "$1"
  fi
}

# The epic verbs, named the same way and for the same reason: a document already
# in somebody else's repository must never name a command their build lacks.
plan::init::gate_epic() {
  if plan::loader::has epic; then
    printf 'plan epic <epic-id> %s\n' "$PLAN_INIT_PLAN_DIR"
  else
    printf '(no epic verb in this build)\n'
  fi
}

plan::init::gate_epic_json() {
  if plan::loader::has epic; then
    printf 'plan epic <epic-id> --json %s   # parse it\nplan epic <epic-id> --write %s  # land it as a file' \
      "$PLAN_INIT_PLAN_DIR" "$PLAN_INIT_PLAN_DIR"
  else
    printf '(no epic verb in this build)'
  fi
}

plan::init::gate_move() {
  if plan::loader::has move; then
    printf 'plan move <id> --to <lane> %s\n' "$PLAN_INIT_PLAN_DIR"
  else
    printf '(no move verb in this build)\n'
  fi
}

plan::init::emit() {
  local zone rel source destination
  zone="$(plan::init::zone_path)"

  plan::init::write_config
  plan::init::mkdir "$zone" "$PLAN_INIT_PLAN_DIR"
  plan::init::mkdir "$zone/lanes" "$PLAN_INIT_PLAN_DIR/lanes"

  while IFS= read -r rel; do
    source="$PLAN_INIT_PAYLOAD/$rel"
    destination="$zone/$rel"
    plan::init::copy "$source" "$destination" "$PLAN_INIT_PLAN_DIR/$rel"
  done < <(plan::init::zone_sources)

  # stories/ is created and left empty. A first story would have to be deleted
  # before it could be believed, and epics/ is earned rather than scaffolded.
  plan::init::mkdir "$zone/stories" "$PLAN_INIT_PLAN_DIR/stories"

  [ "$PLAN_INIT_MARKDOWNLINT" -eq 0 ] || plan::init::emit_markdownlint

  printf 'schemas: %s\n' "$PLAN_XP_SHARE_DIR/schema" >&2
  printf 'templates: %s\n' "$PLAN_INIT_PAYLOAD/templates" >&2
}

# The one file written outside the zone. iteration.start defaults to the day the
# command runs, which is the only non-deterministic thing it does, and is why the
# flag exists: every gated invocation passes it.
plan::init::write_config() {
  local file start
  file="$(plan::init::config_path)"
  if [ -e "$file" ] || [ -L "$file" ]; then
    plan::init::report exists ".plan-xp.yml"
    return 0
  fi
  start="${PLAN_INIT_START:-$(date +%Y-%m-%d)}"
  plan::init::report wrote ".plan-xp.yml"
  [ "$PLAN_INIT_DRY_RUN" -eq 1 ] && return 0
  cat >"$file" <<EOF
plan_dir: $PLAN_INIT_PLAN_DIR
iteration:
  start: "$start"
  length_days: 14
EOF
}

# All three together or none: two configs with no hook entries is a shape nothing
# enforces, and a reader who copied the configs would believe otherwise.
plan::init::emit_markdownlint() {
  local file base
  plan::init::mkdir "$PLAN_INIT_ROOT/.markdownlint" ".markdownlint"
  for file in "$PLAN_INIT_PAYLOAD"/markdownlint/*.jsonc; do
    [ -e "$file" ] || continue
    base="$(basename "$file")"
    plan::init::copy "$file" "$PLAN_INIT_ROOT/.markdownlint/$base" ".markdownlint/$base"
  done
  printf '\n# add these to .pre-commit-config.yaml:\n'
  plan::init::hook_fragment
}

# stdout, so it composes with a redirect, and re-runnable against a zone that
# already exists because it writes nothing at all.
plan::init::print_hooks() {
  plan::init::hook_fragment
}

# The payload's `>>>` lines tell a person copying the file by hand to substitute
# the placeholder. Substituting them too would leave the emitted fragment
# instructing its reader to replace a path that is already correct, so they go.
plan::init::hook_fragment() {
  local fragment="$PLAN_INIT_PAYLOAD/pre-commit-plan-hooks.yaml"
  [ -f "$fragment" ] \
    || plan::helpers::die "init: no hook fragment at $fragment"
  sed -e '/^# >>>/d' -e "s#<PLAN_ZONE>#$PLAN_INIT_PLAN_DIR#g" "$fragment"
}

# The zone this command wrote is validated rather than trusted, by the checks
# that ship beside it. They are reached directly rather than through `validate`,
# because that verb also runs the schema half and reports a census, and a
# scaffold that failed on an absent schema runner would refuse a zone that is
# correct.
plan::init::self_check() {
  local checker="$PLAN_XP_LIBEXEC_ROOT/plan-lint"

  if [ "$PLAN_INIT_DRY_RUN" -eq 1 ]; then
    printf 'self-check: skipped (--dry-run wrote nothing to check)\n' >&2
    return 0
  fi

  if [ ! -x "$checker" ]; then
    printf 'self-check: skipped (no plan-lint beside %s; the zone was written but not validated)\n' \
      "$PLAN_XP_LIBEXEC_ROOT" >&2
    return 0
  fi

  if "$checker" "$(plan::init::zone_path)"; then
    printf 'self-check: ok\n' >&2
  else
    plan::helpers::die "init: the emitted zone does not pass $checker"
  fi
}

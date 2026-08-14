# shellcheck shell=bash
: 'desc: shared setup and fixture helpers for every bats file in this suite'

_common_setup() {
  load_libraries

  PROJECT_DIR="$(cd -P "$BATS_TEST_DIRNAME/.." && pwd)"
  PLAN="$PROJECT_DIR/bin/plan"
  LINT="$PROJECT_DIR/libexec/plan-lint"
  FIXTURE="$PROJECT_DIR/share/example"
  export PROJECT_DIR PLAN LINT FIXTURE

  # pre-commit and git-driven runners export repo-local variables that make an
  # inner git call operate on the outer repository. A test that copies a fixture
  # and runs a tool inside it must not inherit them.
  sanitise_git_env
}

# The checks, reached the way the verbs reach them. They live under libexec/ and
# off PATH, and the record library they read is bound by the caller — so a case
# that drove them any other way would be exercising a resolution nothing ships.
check() { # check [--rank-fix|--rank-slots] <zone>
  PLAN_XP_LIB_DIR="$PROJECT_DIR/lib" "$LINT" "$@"
}

load_libraries() {
  bats_load_library bats-support
  bats_load_library bats-assert
  bats_load_library bats-file
}

# Array-safe under `set -u`: an empty variable list must expand to nothing rather
# than to one empty argument.
sanitise_git_env() {
  local -a vars=()
  if command -v git > /dev/null 2>&1; then
    mapfile -t vars < <(git rev-parse --local-env-vars 2> /dev/null || true)
  fi
  [ "${#vars[@]}" -eq 0 ] || unset "${vars[@]}"
}

# The fixture is a whole project, not a bare zone: the copy is the project root
# and the path returned is the zone inside it. That is what lets the config at
# that root be found by the upward walk.
copy_fixture() { # copy_fixture <name> -> <zone path>
  local name="$1"
  cp -R "$FIXTURE" "$BATS_TEST_TMPDIR/$name"
  printf '%s\n' "$BATS_TEST_TMPDIR/$name/docs/plan"
}

project_of() { # project_of <zone path> -> <project root>
  printf '%s\n' "${1%/docs/plan}"
}

replace_section() { # replace_section <file> <heading> <body...>
  local file="$1" heading="$2"
  shift 2
  awk -v heading="$heading" -v body="$(printf '%s\n' "$@")" '
    $0 == heading { print; print ""; printf "%s", body; skip=1; next }
    skip && /^## / { skip=0; print "" }
    skip { next }
    { print }
  ' "$file" > "$file.tmp"
  mv "$file.tmp" "$file"
}

# Swap the first two entry blocks of a lane file so its order violates R2 without
# changing any entry's content.
make_todo_illegal() { # make_todo_illegal <file>
  local file="$1"
  awk 'BEGIN { RS=""; ORS="\n\n" }
    NR == 1 { header=$0; next }
    NR == 2 { first=$0; next }
    NR == 3 { print header; print $0; print first; next }
    { print }
  ' "$file" > "$file.tmp"
  mv "$file.tmp" "$file"
}

# The fixture closes one story, which cannot express an order. This retires the
# only review entry so closed.yml carries two dated entries to compare.
close_review() { # close_review <zone> <date>
  local zone="$1" date="$2"
  # shellcheck disable=SC2016  # $schema is a literal modeline, not an expansion
  printf '%s\n' \
    '# yaml-language-server: $schema=../../../../schema/plan-lane.schema.json' \
    'lane: review' 'stories: []' > "$zone/lanes/review.yml"
  cat >> "$zone/lanes/closed.yml" << EOF
  - id: "003"
    slug: supervised-child-runtime
    type: spike
    points: 3
    needs: ["002"]
    outcome: done
    closed: "$date"
EOF
}

# A source tree the installer accepts, without the repository around it. The
# installer branches on what the tree holds, so a test that needs a tree missing
# one file copies this and removes it rather than mutating the checkout.
source_copy() { # source_copy <destination>
  local dest="$1" entry
  mkdir -p "$dest"
  for entry in install.sh uninstall.sh install-common.sh VERSION \
    bin lib libexec share completions man; do
    cp -R "$PROJECT_DIR/$entry" "$dest/"
  done
}

# PATH with every directory providing the named command removed, so a test can
# reach the branch a tool's absence selects. Filtering the entry is the only way
# to hide a command: a shim placed in front is still a command that resolves.
#
# Every directory is tested directly rather than resolving the command once and
# dropping that one directory. A tool reachable from two entries — a devShell and
# a user profile both carrying it — would survive the single-directory form, and
# the test would then silently exercise the tool-present branch it was written to
# avoid.
path_without() { # path_without <command> -> <path>
  local drop="$1" dir out=""
  local -a dirs=()
  IFS=: read -ra dirs <<< "$PATH"
  for dir in "${dirs[@]}"; do
    [ -n "$dir" ] || continue
    if [ -x "$dir/$drop" ]; then continue; fi
    out="${out:+$out:}$dir"
  done
  printf '%s\n' "$out"
}

# The summary's bounds are the schema's, so a case about them asks the schema
# runner rather than the linter. It is a devShell tool like every other gate here
# and its absence is a broken environment, not a case to skip quietly.
schema_check() { # schema_check <lane file>
  check-jsonschema --schemafile "$PROJECT_DIR/share/schema/plan-lane.schema.json" "$1"
}

# Replace every entry's summary in a lane file with one value, so a bounds case
# states the length it is testing and nothing else.
write_summary() { # write_summary <lane file> <text>
  local file="$1" text="$2"
  awk -v text="$text" '
    /^[ \t]+summary:/ { match($0, /^[ \t]+/)
                        printf "%ssummary: \"%s\"\n", substr($0, 1, RLENGTH), text; next }
    { print }
  ' "$file" > "$file.tmp"
  mv "$file.tmp" "$file"
}

# Respell every summary in a lane file as a two-line block scalar of the given
# style, so a case can hand the same value to the schema and to the linter.
block_summary() { # block_summary <lane file> <style>
  local file="$1" style="$2"
  awk -v style="$style" '
    /^[ \t]+summary:/ {
      match($0, /^[ \t]+/); indent = substr($0, 1, RLENGTH)
      printf "%ssummary: %s\n", indent, style
      printf "%s  first line of a summary long enough to clear the sixty character floor\n", indent
      printf "%s  and a second line after it\n", indent
      next
    }
    { print }
  ' "$file" > "$file.tmp"
  mv "$file.tmp" "$file"
}

# A single-line string of exactly N characters, carrying no quote or backslash so
# it lands in a double-quoted YAML scalar unescaped.
head_chars() { # head_chars <n>
  printf 'a%.0s' $(seq "$1")
}

first_id() { # first_id <lane file>
  grep -m1 '^[[:space:]]*-[[:space:]]*id:' "$1" | tr -dc '0-9'
}

# Rewrite a project's config so a test can move the zone without touching any
# other file. Used by the host-binding cases.
write_config() { # write_config <project root> <plan_dir>
  cat > "$1/.plan-xp.yml" << EOF
plan_dir: $2
iteration:
  start: "2026-07-06"
  length_days: 14
EOF
}

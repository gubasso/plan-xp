# shellcheck shell=bash
: 'desc: shared setup and fixture helpers for every bats file in this suite'

_common_setup() {
  load_libraries

  PROJECT_DIR="$(cd -P "$BATS_TEST_DIRNAME/.." && pwd)"
  CHECK="$PROJECT_DIR/bin/check-plan"
  PLAN="$PROJECT_DIR/bin/plan"
  FIXTURE="$PROJECT_DIR/share/example"
  export PROJECT_DIR CHECK PLAN FIXTURE

  # pre-commit and git-driven runners export repo-local variables that make an
  # inner git call operate on the outer repository. A test that copies a fixture
  # and runs a tool inside it must not inherit them.
  sanitise_git_env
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
# and the path returned is the zone inside it. That is what lets the two config
# keys resolve a real project root instead of a guess.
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

first_id() { # first_id <lane file>
  grep -m1 '^[[:space:]]*-[[:space:]]*id:' "$1" | tr -dc '0-9'
}

# Rewrite a zone's config so a test can move the project root without touching
# any other file. Used by the host-binding cases.
write_config() { # write_config <zone> <docs_root> <plan_zone>
  cat > "$1/config.yml" << EOF
docs_root: $2
plan_zone: $3
iteration:
  start: "2026-07-06"
  length_days: 14
EOF
}

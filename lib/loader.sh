# shellcheck shell=bash
: 'desc: source-on-dispatch loader binding one verb to one file under libexec'

# One public function per file, and the filename encodes the function name:
# libexec/commands/cmd_<verb>.sh defines plan::cmd::<verb>. A verb file is
# sourced only when that verb runs, so startup cost stays flat as verbs are
# added and a syntax error in one verb cannot break the others.

plan::loader::file_for() { # file_for <verb>
  printf '%s/cmd_%s.sh\n' "$PLAN_XP_LIBEXEC_DIR" "$1"
}

plan::loader::has() { # has <verb>
  [ -f "$(plan::loader::file_for "$1")" ]
}

plan::loader::load() { # load <verb>
  local verb="$1" file
  file="$(plan::loader::file_for "$verb")"
  [ -f "$file" ] || plan::helpers::die -c 2 \
    "unknown command '$verb'; run 'plan help' for the commands this build ships"
  # shellcheck source=/dev/null  # resolved at dispatch; one file per verb
  source "$file"
  # The filename promised a function. Checking it here turns a silent no-op into
  # a named error at the one place that can still say which file was wrong.
  declare -F "plan::cmd::${verb}" >/dev/null \
    || plan::helpers::die -c 2 "command file $file defines no plan::cmd::${verb}"
}

# The shipped verb list is derived from the filesystem on every call rather than
# held in a constant, so adding a verb file is the whole act of adding a verb.
plan::loader::verbs() {
  local file base
  for file in "$PLAN_XP_LIBEXEC_DIR"/cmd_*.sh; do
    [ -e "$file" ] || continue
    base="$(basename "$file" .sh)"
    printf '%s\n' "${base#cmd_}"
  done | sort
}

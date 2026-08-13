# shellcheck shell=bash
: 'desc: plan help — the commands this build ships, and the ones it does not'

# The shipped list is read from the filesystem, so it can never claim a verb the
# build does not carry. The planned list is written out deliberately under its
# own heading: a reader who has seen the roadmap will look for `plan board`, and
# silence would read as a broken install rather than as unbuilt work.
plan::cmd::help() {
  cat <<'USAGE'
plan — a plan zone you can validate, for a project whose docs you own.

usage:
  plan <command> [<args>]
  plan --help
  plan --version

A verb that reads the record takes the plan directory as an optional argument.
With none, the zone is found by walking up to .plan-xp.yml, so the verb runs
from anywhere inside a project; with one, the walk starts there instead, which
is how another project's zone is reached.

commands in this build:
USAGE

  local verb
  while IFS= read -r verb; do
    printf '  %s\n' "$verb"
  done < <(plan::loader::verbs)

  cat <<'USAGE'

not implemented in this build:
  Each of the following is a story in this project's own plan record, not a
  command you can run. Until one lands, the capability it names is unavailable.

    fix  board  graph  velocity  flow  epics  dashboard  doctor

  The rank repair is available through the check-plan program shipped beside
  this one:

    check-plan --rank-slots <plan-dir>
    check-plan --rank-fix <plan-dir>

exit codes:
  0  the command did what was asked
  1  a check the command performs did not hold
  2  the invocation itself was wrong

documentation:
  https://github.com/gubasso/plan-xp
USAGE
}

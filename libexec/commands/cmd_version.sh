# shellcheck shell=bash
: 'desc: plan version — the version string, as data on stdout'

# One bare version string on stdout and nothing else, so a caller can capture it
# without stripping a banner. The VERSION file is the single authoring source;
# nothing here holds a second copy that could disagree with it.
plan::cmd::version() {
  [ "$#" -eq 0 ] || plan::helpers::die -c 2 "version takes no arguments"
  plan::helpers::version_string
}

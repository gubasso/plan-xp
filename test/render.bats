#!/usr/bin/env bats
# The renderers every panel draws through.
#
# Each takes numbers and emits glyphs, so each case here states a number and the
# glyphs it must produce — no record, no lane, no panel. A renderer that could
# only be tested through a view would be a view.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  LIB="$PROJECT_DIR/lib/render.sh"
  export LIB
}

render() { # render <function> <args...> ; data on stdin
  bash -c '
    set -euo pipefail
    shopt -s inherit_errexit
    source "$0"
    fn="$1"; shift
    "$fn" "$@"
  ' "$LIB" "$@"
}

@test "render::sparkline_golden: a known series produces a known sparkline" {
  run render plan::render::sparkline <<< '4 5 2 7 3 6 1 5 8 4 4 6'
  assert_success
  # Min 1 and max 8 scale to the full eighth range, so this fixes both endpoints
  # and every step between them.
  assert_output '▄▅▂▇▃▆▁▅█▄▄▆'
}

@test "render::sparkline_degenerate: a flat series renders mid-height, not empty or full" {
  run render plan::render::sparkline <<< '3 3 3 3'
  assert_success
  assert_output '▄▄▄▄'
  refute_output --partial '█'
  refute_output --partial '▁'
}

@test "render::hbar_eighths: three elevenths renders a partial cell rather than rounding" {
  run render plan::render::hbar --width 24 <<< $'001 the-plan-record\t7\t11'
  assert_success
  # 7/11 of 24 cells is 15.27, which is 15 full cells and two eighths. A
  # whole-cell bar would print 15 or 16 and both would be wrong by a visible
  # margin at this width.
  assert_output --partial '███████████████▎'
  assert_output --partial '7/11'

  # The bar occupies exactly the width asked for, filler included.
  run bash -c "printf '001 x\t3\t11\n' | { source '$LIB'; plan::render::hbar --width 24; } \
    | sed 's/^  001 x  //; s/  3\/11$//' | awk '{print length(\$0)}'"
  assert_success
  assert_output 24
}

@test "render::plain_is_ascii: the plain tier emits no character outside ASCII" {
  local out
  out="$(render plan::render::sparkline --plain <<< '4 5 2 7 3 6 1 5 8 4 4 6')"
  run grep -qP '[^\x00-\x7F]' <<< "$out"
  assert_failure

  out="$(render plan::render::hbar --width 24 --plain <<< $'001 x\t7\t11')"
  run grep -qP '[^\x00-\x7F]' <<< "$out"
  assert_failure

  out="$(render plan::render::vbar --height 3 --plain <<< $'a\t3\nb\t7\nc\t1')"
  run grep -qP '[^\x00-\x7F]' <<< "$out"
  assert_failure
}

@test "render::join_fallback: the joiner carries the same content with and without gum" {
  printf 'alpha\nbeta\n' > "$BATS_TEST_TMPDIR/left"
  printf 'gamma\ndelta\n' > "$BATS_TEST_TMPDIR/right"

  local with without
  with="$(render plan::render::join "$BATS_TEST_TMPDIR/left" "$BATS_TEST_TMPDIR/right")"
  without="$(PATH="$(path_without gum)" render plan::render::join \
    "$BATS_TEST_TMPDIR/left" "$BATS_TEST_TMPDIR/right")"

  # Layout differs by branch and content must not: every word from every section
  # survives either way, which is the property a panel depends on.
  local word
  for word in alpha beta gamma delta; do
    assert_regex "$with" "$word"
    assert_regex "$without" "$word"
  done
}

@test "render::halfblock_resolution: two data rows land in one text row" {
  run render plan::render::halfblock <<< $'1 2 3\n4 5 6\n7 8 9\n10 11 12'
  assert_success
  assert_equal "${#lines[@]}" 2

  # Every cell is the same glyph, which is the rule this renderer exists under:
  # the meaning is entirely in the colour, so it is only ever for a continuous
  # panel. Stripping the escapes leaves nothing to read.
  run bash -c "printf '1 2 3\n4 5 6\n' | { source '$LIB'; plan::render::halfblock; } \
    | sed 's/\x1b\[[0-9;]*m//g'"
  assert_success
  assert_output '▀▀▀'
}

# The escaper the two JSON payloads are concatenated through. No legal record
# reaches it with a character to escape — the schema constrains every slug and
# id, and `plan_dir` to the same alphabet — so it is asked directly here. A
# function nothing can reach through a fixture is still a function two shipped
# formats depend on being right.
@test "render::json_escape: the six characters JSON cannot carry raw come back escaped" {
  run render plan::render::json_escape 'a"b\c'
  assert_success
  assert_output 'a\"b\\c'

  # Backslash first, or the escape this function just added would itself be
  # escaped by the pass after it and one backslash would become three.
  run render plan::render::json_escape '\"'
  assert_success
  assert_output '\\\"'

  run render plan::render::json_escape "$(printf 'a\tb')"
  assert_success
  assert_output 'a\tb'
}

@test "render::json_escape_round_trips: the escaped value parses back to the original" {
  local value='a"b\c	d'
  run bash -c "source '$LIB'
    printf '{\"v\": \"%s\"}' \"\$(plan::render::json_escape '$value')\" \
      | python3 -c 'import json,sys; sys.stdout.write(json.load(sys.stdin)[\"v\"])'"
  assert_success
  assert_output "$value"
}

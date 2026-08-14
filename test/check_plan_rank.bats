#!/usr/bin/env bats
# The writer's four guarantees and the two legal ranking rules.
#
# The writer is deterministic, byte-identical on legal input, idempotent, and
# non-canonical. Every case below falsifies exactly one of those.

setup() {
  load 'test_helper/common-setup'
  _common_setup
}

@test "illegal: repair makes an illegal order legal without touching any entry" {
  zone="$(copy_fixture illegal)"
  make_todo_illegal "$zone/lanes/todo.yml"
  grep -q '^# yaml-language-server:' "$zone/lanes/todo.yml"

  run check --rank-fix "$zone"
  assert_success
  run check "$zone"
  assert_success

  # Comments, modelines, and blank lines survive.
  grep -q '^# yaml-language-server:' "$zone/lanes/todo.yml"
  grep -q '^$' "$zone/lanes/todo.yml"

  # Every entry line survives the move unchanged; only the order differs. A
  # writer that re-serialised an entry or dropped a field fails here.
  diff <(grep -v '^[[:space:]]*$' "$FIXTURE/docs/plan/lanes/todo.yml" | sort) \
    <(grep -v '^[[:space:]]*$' "$zone/lanes/todo.yml" | sort)
}

@test "identity: legal input is byte-identical after a repair" {
  zone="$(copy_fixture identity)"
  cp "$zone/lanes/todo.yml" "$BATS_TEST_TMPDIR/todo.before"
  run check --rank-fix "$zone"
  assert_success
  diff -u "$BATS_TEST_TMPDIR/todo.before" "$zone/lanes/todo.yml"
}

@test "noncanonical: a different legal permutation is also a fixed point" {
  zone="$(copy_fixture noncanonical)"
  sed -i 's/needs: \["006"\]/needs: ["002"]/' "$zone/lanes/todo.yml"
  make_todo_illegal "$zone/lanes/todo.yml"
  cp "$zone/lanes/todo.yml" "$BATS_TEST_TMPDIR/todo.before"
  run check --rank-fix "$zone"
  assert_success
  diff -u "$BATS_TEST_TMPDIR/todo.before" "$zone/lanes/todo.yml"
}

@test "nonewline: a file with no final newline keeps none" {
  zone="$(copy_fixture nonewline)"
  printf '%s' "$(cat "$zone/lanes/todo.yml")" > "$BATS_TEST_TMPDIR/todo.stripped"
  mv "$BATS_TEST_TMPDIR/todo.stripped" "$zone/lanes/todo.yml"
  cp "$zone/lanes/todo.yml" "$BATS_TEST_TMPDIR/todo.before"
  run check --rank-fix "$zone"
  assert_success
  diff -u "$BATS_TEST_TMPDIR/todo.before" "$zone/lanes/todo.yml"
}

@test "slots: reported slots compose into one legal order, so no id repeats" {
  zone="$(copy_fixture slots)"
  make_todo_illegal "$zone/lanes/todo.yml"
  check --rank-slots "$zone" > "$BATS_TEST_TMPDIR/slots.txt"
  run awk '
    /\.yml$/ { split("", seen); next }
    { for (i = 2; i <= NF; i++) if (seen[$i]++) { print "slot id repeated: " $i; exit 1 } }
  ' "$BATS_TEST_TMPDIR/slots.txt"
  assert_success
}

@test "idempotent: a second repair has nothing left to do" {
  zone="$(copy_fixture idempotent)"
  make_todo_illegal "$zone/lanes/todo.yml"
  check --rank-fix "$zone"
  cp "$zone/lanes/todo.yml" "$BATS_TEST_TMPDIR/todo.once"
  run check --rank-fix "$zone"
  assert_success
  diff -u "$BATS_TEST_TMPDIR/todo.once" "$zone/lanes/todo.yml"
}

@test "cyclefix: a cycle exits non-zero and changes nothing" {
  zone="$(copy_fixture cyclefix)"
  sed -i 's/needs: \["006"\]/needs: ["013"]/' "$zone/lanes/todo.yml"
  cp "$zone/lanes/backlog.yml" "$BATS_TEST_TMPDIR/backlog.before"
  run check --rank-fix "$zone"
  assert_failure
  diff -u "$BATS_TEST_TMPDIR/backlog.before" "$zone/lanes/backlog.yml"
}

@test "epicrank: an epic is not a sequencing fact, so repair ignores kinship" {
  zone="$(copy_fixture epicrank)"
  sed -i 's/^    tags: \[release\]$/    epic: "014"/' "$zone/lanes/todo.yml"
  make_todo_illegal "$zone/lanes/todo.yml"
  run check --rank-fix "$zone"
  assert_success
  grep -q '^    epic: "014"$' "$zone/lanes/todo.yml"
  [ "$(first_id "$zone/lanes/todo.yml")" = 006 ]
}

@test "closedorder: a close date out of sequence warns and never gates" {
  zone="$(copy_fixture closedorder)"
  close_review "$zone" 2026-07-15
  check "$zone" 2> "$BATS_TEST_TMPDIR/warned.txt"
  grep -q 'append-only log' "$BATS_TEST_TMPDIR/warned.txt"
}

@test "closedrepair: the writer restores the log order and then falls silent" {
  zone="$(copy_fixture closedrepair)"
  close_review "$zone" 2026-07-15
  check --rank-fix "$zone" 2> /dev/null
  [ "$(first_id "$zone/lanes/closed.yml")" = 003 ]

  # A clean record emits nothing at all on stderr: no failure, and no warning.
  check "$zone" 2> "$BATS_TEST_TMPDIR/quiet.txt"
  [ ! -s "$BATS_TEST_TMPDIR/quiet.txt" ]

  cp "$zone/lanes/closed.yml" "$BATS_TEST_TMPDIR/closed.once"
  check --rank-fix "$zone"
  diff -u "$BATS_TEST_TMPDIR/closed.once" "$zone/lanes/closed.yml"
}

# The writer's temporary file is the one piece of state it creates, and it sits
# beside the lane it repairs rather than in TMPDIR. A run that dies after mktemp
# must not leave a `.rank.*` behind: an unexplained file in the user's record
# directory is partial repair state presented as part of the record.
#
# The failure is forced rather than raced. `mv` is shadowed by a shim that fails,
# so the writer dies at a known point with the temporary file already written,
# which is exactly the window the trap exists to cover.
@test "ranktmp: an interrupted repair leaves no temporary file in the record" {
  zone="$(copy_fixture ranktmp)"
  make_todo_illegal "$zone/lanes/todo.yml"

  local shim="$BATS_TEST_TMPDIR/shim"
  mkdir -p "$shim"
  printf '%s\n' '#!/usr/bin/env bash' 'exit 1' > "$shim/mv"
  chmod +x "$shim/mv"

  # The linter directly, not the `check` helper: `env` runs a program and a
  # shell function is not one, so routing through the helper here would exit 127
  # and the assertion below would pass on a command that never ran.
  run env PATH="$shim:$PATH" PLAN_XP_LIB_DIR="$PROJECT_DIR/lib" "$LINT" --rank-fix "$zone"
  assert_failure

  run find "$zone/lanes" -name '*.rank.*'
  assert_success
  assert_output ''
}

@test "closedidentity: an already-ordered log is a fixed point" {
  zone="$(copy_fixture closedidentity)"
  close_review "$zone" 2026-08-15
  cp "$zone/lanes/closed.yml" "$BATS_TEST_TMPDIR/closed.before"
  run check --rank-fix "$zone"
  assert_success
  diff -u "$BATS_TEST_TMPDIR/closed.before" "$zone/lanes/closed.yml"
}

@test "closedstable: entries closed on one day keep their authored order" {
  zone="$(copy_fixture closedstable)"
  close_review "$zone" 2026-08-01
  cp "$zone/lanes/closed.yml" "$BATS_TEST_TMPDIR/closed.before"
  run check --rank-fix "$zone"
  assert_success
  diff -u "$BATS_TEST_TMPDIR/closed.before" "$zone/lanes/closed.yml"
}

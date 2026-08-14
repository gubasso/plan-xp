#!/usr/bin/env bats
# `plan init`: the one verb that writes into a project plan-xp did not previously
# touch, so every case here is about what it refuses to do.
#
# The host is a bare directory rather than a copied fixture: the whole point is a
# project with no record, and starting from one that has a record would test a
# different verb.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  HOST="$BATS_TEST_TMPDIR/host"
  mkdir -p "$HOST/docs"
  export HOST
}

# --iteration-start on every gated invocation: the default is the day the run
# happens, which is the one non-deterministic thing this verb does.
init() { # init <args...>
  "$PLAN" init --root "$HOST" --iteration-start 2026-08-17 "$@"
}

@test "plan_init::emits_a_valid_zone: a non-interactive run produces a zone the linter accepts" {
  run init --plan-dir docs/plan
  assert_success

  run check "$HOST/docs/plan"
  assert_success
}

# Discovered from the payload rather than enumerated here. An enumeration goes on
# naming the files it was written with, and a payload that gains a member would
# gain it silently.
@test "plan_init::emits_the_whole_payload: every payload member reaches the zone" {
  init --plan-dir docs/plan

  local name
  for file in "$PROJECT_DIR"/share/init/*.md; do
    name="$(basename "$file")"
    assert_file_exist "$HOST/docs/plan/$name"
  done
  for file in "$PROJECT_DIR"/share/init/lanes/*.yml; do
    name="$(basename "$file")"
    assert_file_exist "$HOST/docs/plan/lanes/$name"
  done
  assert_dir_exist "$HOST/docs/plan/stories"
}

# Earned rather than scaffolded, both of them. An invented first story would have
# to be deleted before it could be believed.
@test "plan_init::creates_no_epics_and_no_first_story" {
  init --plan-dir docs/plan

  assert_dir_not_exist "$HOST/docs/plan/epics"
  run find "$HOST/docs/plan/stories" -type f
  assert_output ''
}

@test "plan_init::is_create_only: a second run writes nothing and exits zero" {
  init --plan-dir docs/plan
  local before
  before="$(find "$HOST" -type f -exec md5sum {} + | sort)"

  run init --plan-dir docs/plan
  assert_success
  assert_output --partial 'exists  .plan-xp.yml'
  refute_output --regexp '^wrote '

  assert_equal "$(find "$HOST" -type f -exec md5sum {} + | sort)" "$before"
}

@test "plan_init::fills_a_partial_zone: a zone missing one lane file gains exactly that file" {
  init --plan-dir docs/plan
  rm "$HOST/docs/plan/lanes/review.yml"

  run init --plan-dir docs/plan
  assert_success
  assert_output --partial 'wrote   docs/plan/lanes/review.yml'
  assert_file_exist "$HOST/docs/plan/lanes/review.yml"

  run check "$HOST/docs/plan"
  assert_success
}

@test "plan_init::refuses_a_conflicting_config: an existing plan_dir disagreement exits 1 naming both" {
  printf 'plan_dir: other/place\niteration:\n  start: "2026-01-01"\n  length_days: 14\n' \
    > "$HOST/.plan-xp.yml"

  run init --plan-dir docs/plan
  assert_failure 1
  assert_output --partial 'other/place'
  assert_output --partial 'docs/plan'
  # Preflight refuses before the first byte, so no half-zone is left behind.
  assert_dir_not_exist "$HOST/docs/plan"
}

# The refusal, not a pty. `script` is not in the devShell, and the case that
# matters is the one a pipeline hits.
@test "plan_init::requires_a_plan_dir_without_a_tty: no --plan-dir and no terminal exits 2" {
  run bash -c "'$PLAN' init --root '$HOST' < /dev/null"
  assert_failure 2
  assert_output --partial 'stdin is not a terminal'
  assert_dir_not_exist "$HOST/docs/plan"
}

@test "plan_init::rejects_an_unsafe_path: an absolute plan dir, and one carrying .., each exit 2" {
  run init --plan-dir /etc/plan
  assert_failure 2
  assert_output --partial 'must be relative'

  run init --plan-dir ../plan
  assert_failure 2
  assert_output --partial "must carry no '.' or '..' segment"

  run init --plan-dir docs/../../plan
  assert_failure 2
}

@test "plan_init::dry_run_writes_nothing: the tree is unchanged and the verb says so" {
  run init --plan-dir docs/plan --dry-run
  assert_success
  assert_output --partial 'would   .plan-xp.yml'
  # The report column, not the word: the skipped self-check says "wrote nothing".
  refute_output --regexp '^wrote '

  assert_file_not_exist "$HOST/.plan-xp.yml"
  assert_dir_not_exist "$HOST/docs/plan"
}

# A skipped check must not read as a passing one. This is the shape a missing
# optional tool takes everywhere else in the program.
@test "plan_init::reports_a_skipped_self_check: a missing linter is named" {
  local fake="$BATS_TEST_TMPDIR/fakeroot"
  mkdir -p "$fake/bin"
  cp -R "$PROJECT_DIR/lib" "$PROJECT_DIR/libexec" "$PROJECT_DIR/share" "$fake/"
  cp "$PROJECT_DIR/VERSION" "$fake/"
  cp "$PLAN" "$fake/bin/plan"
  # The verbs stay; the checks go. That is the tree an install would leave if the
  # linter were missing, and the point is that init still writes the zone.
  rm -f "$fake/libexec/plan-lint"

  run "$fake/bin/plan" init --root "$HOST" --plan-dir docs/plan --iteration-start 2026-08-17
  assert_success
  assert_output --partial 'self-check: skipped'
  assert_file_exist "$HOST/docs/plan/lanes/todo.yml"
}

@test "plan_init::refuses_a_conflicting_md043: a host config naming MD043 exits 1" {
  printf '{ "MD043": { "headings": ["# x"] } }\n' > "$HOST/.markdownlint.json"

  run init --plan-dir docs/plan --markdownlint
  assert_failure 1
  assert_output --partial 'MD043'
  assert_dir_not_exist "$HOST/.markdownlint"
}

@test "plan_init::markdownlint_lands_configs_and_prints_hooks: all three together" {
  run init --plan-dir docs/plan --markdownlint
  assert_success
  assert_file_exist "$HOST/.markdownlint/story.markdownlint-cli2.jsonc"
  assert_file_exist "$HOST/.markdownlint/epic.markdownlint-cli2.jsonc"
  assert_output --partial 'md-story'
  assert_output --partial 'md-epic'
}

# stdout, so it composes with a redirect, and it writes nothing at all — which is
# what lets it be re-run against a zone that already exists.
@test "plan_init::print_hooks_substitutes_the_zone_and_writes_nothing" {
  run init --plan-dir _docs/work --print-hooks
  assert_success
  assert_output --partial "'^_docs/work/lanes/.*\\.yml\$'"
  refute_output --partial '<PLAN_ZONE>'
  # The hand-copy instruction is dropped: telling a reader to substitute a path
  # that is already substituted is worse than saying nothing.
  refute_output --partial 'SUBSTITUTE'

  assert_file_not_exist "$HOST/.plan-xp.yml"
  assert_dir_not_exist "$HOST/_docs"
}

# The modelines resolve relative to share/init/ and point at nothing once the file
# lands anywhere else, so they are stripped and the real location is printed.
@test "plan_init::drops_the_schema_modelines_and_names_the_schemas" {
  run init --plan-dir docs/plan
  assert_success
  assert_output --partial 'schemas:'

  run grep -r 'yaml-language-server' "$HOST"
  assert_failure
}

# The config is the one file that lands outside the zone, and the linter is what
# proves the placement is the one it expects.
@test "plan_init::writes_the_root_config_outside_the_zone" {
  init --plan-dir _docs/work

  assert_file_exist "$HOST/.plan-xp.yml"
  assert_file_not_exist "$HOST/_docs/work/.plan-xp.yml"
  assert_file_not_exist "$HOST/_docs/work/config.yml"

  run grep -c 'plan_dir: _docs/work' "$HOST/.plan-xp.yml"
  assert_output '1'
}

@test "plan_init::a_destination_occupied_by_a_file_is_refused" {
  printf 'not a directory\n' > "$HOST/docs/plan"

  run init --plan-dir docs/plan
  assert_failure 1
  assert_output --partial 'is not a directory'
  # Create-only forbids removing it, so the file is still exactly what it was.
  assert_equal "$(cat "$HOST/docs/plan")" 'not a directory'
}

@test "plan_init::rejects_an_unknown_flag" {
  run init --plan-dir docs/plan --force
  assert_failure 2
  assert_output --partial 'unknown argument'
}

# A dangling link is the case a test for an existing file does not cover: the
# link is there, its target is not, and a redirection into it creates the target
# wherever it points. The destination is inside the zone and the escape is not.
@test "plan_init::leaves_a_symlinked_destination_alone" {
  local outside="$BATS_TEST_TMPDIR/outside"
  mkdir -p "$outside" "$HOST/docs/plan"
  ln -s "$outside/escaped.md" "$HOST/docs/plan/README.md"

  run init --plan-dir docs/plan
  assert_success
  assert_output --partial 'exists  docs/plan/README.md'
  assert_file_not_exist "$outside/escaped.md"
}

# The zone directory itself, where following the link would put every member of
# the payload outside the root rather than one file.
@test "plan_init::refuses_a_symlinked_zone" {
  local outside="$BATS_TEST_TMPDIR/outside"
  mkdir -p "$outside"
  ln -s "$outside" "$HOST/docs/plan"

  run init --plan-dir docs/plan
  assert_failure 1
  assert_output --partial 'is a symlink'
  assert_file_not_exist "$outside/README.md"
  assert_file_not_exist "$HOST/.plan-xp.yml"
}

# Preflight owns every destination, including the ones only --markdownlint
# reaches. Discovering this one during emission would leave the whole zone
# written behind a refusal that was knowable before the first byte.
@test "plan_init::refuses_an_occupied_markdownlint_dir_before_writing" {
  printf 'not a directory\n' > "$HOST/.markdownlint"

  run init --plan-dir docs/plan --markdownlint
  assert_failure 1
  assert_output --partial 'is not a directory'
  assert_file_not_exist "$HOST/.plan-xp.yml"
  assert_dir_not_exist "$HOST/docs/plan"
}

# The refusal has to cover every name markdownlint-cli2 discovers, not the
# handful that are common. A name the scan omits is a host config that wins over
# the shipped shape while init reports the gate as landed.
@test "plan_init::refuses_a_conflicting_md043_in_every_discovered_name" {
  local name
  for name in .markdownlint.yaml .markdownlint.yml .markdownlint.json \
    .markdownlint.jsonc .markdownlint.js .markdownlint.cjs .markdownlint.mjs \
    .markdownlint-cli2.yaml .markdownlint-cli2.jsonc .markdownlint-cli2.cjs \
    .markdownlint-cli2.mjs; do
    printf 'MD043: { headings: ["# x"] }\n' > "$HOST/$name"

    run init --plan-dir docs/plan --markdownlint
    assert_failure 1
    assert_output --partial 'MD043'
    assert_dir_not_exist "$HOST/.markdownlint"

    rm -f "$HOST/$name"
  done
}

# The config schema constrains both values this verb writes, and the linter does
# not check either shape — so without a preflight the command reports ok having
# emitted a file the shipped schema rejects.
@test "plan_init::refuses_values_the_config_schema_rejects" {
  run init --plan-dir 'docs/my plan'
  assert_failure 2
  assert_output --partial '--plan-dir'

  run "$PLAN" init --root "$HOST" --plan-dir docs/plan --iteration-start not-a-date
  assert_failure 2
  assert_output --partial '--iteration-start'

  # Date-shaped is not enough: February has no thirtieth.
  run "$PLAN" init --root "$HOST" --plan-dir docs/plan --iteration-start 2026-02-30
  assert_failure 2
  assert_output --partial '--iteration-start'

  assert_file_not_exist "$HOST/.plan-xp.yml"
  assert_dir_not_exist "$HOST/docs/plan"
}

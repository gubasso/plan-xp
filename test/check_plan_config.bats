#!/usr/bin/env bats
# The host binding: how the root config locates the project root that an outbound
# reference resolves against.
#
# The root is the directory holding `.plan-xp.yml`, found by walking up from the
# zone. These cases are the reason the file sits there rather than in the zone:
# every one of them is a layout a depth computed from the argument would get
# wrong, and the last three are what a required file buys over an optional one.

setup() {
  load 'test_helper/common-setup'
  _common_setup
}

@test "config: a docs root that is not 'docs' resolves correctly" {
  zone="$(copy_fixture underscore)"
  project="$(project_of "$zone")"
  mv "$project/docs" "$project/_docs"
  write_config "$project" _docs/plan
  # An Amends path is project-root-relative, so renaming the docs directory
  # renames what those paths point at. Rewriting them here is what the adopting
  # project would do; leaving them stale is a different test, below.
  sed -i 's#`docs/#`_docs/#' "$project/_docs/plan"/stories/*.md "$project/_docs/plan"/epics/*.md

  run "$CHECK" "$project/_docs/plan"
  assert_success
  # A resolver that hardcoded 'docs' anywhere would fail here rather than pass.
  assert_file_exist "$project/_docs/reference/session-storage.md"
}

@test "config: a zone deeper than two levels resolves against the real project root" {
  zone="$(copy_fixture deep)"
  project="$(project_of "$zone")"
  mkdir -p "$project/docs/work"
  mv "$project/docs/plan" "$project/docs/work/plan"
  write_config "$project" docs/work/plan

  run "$CHECK" "$project/docs/work/plan"
  assert_success
}

@test "config: an absent config file fails rather than guessing a root" {
  zone="$(copy_fixture absent)"
  project="$(project_of "$zone")"
  rm "$project/.plan-xp.yml"

  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial '.plan-xp.yml'
  assert_output --partial 'required file is absent'
}

@test "config: an absent field is named rather than only the file" {
  zone="$(copy_fixture fieldless)"
  project="$(project_of "$zone")"
  printf 'plan_dir: docs/plan\niteration:\n  start: "2026-07-06"\n' > "$project/.plan-xp.yml"

  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'iteration.length_days is absent'
}

@test "config: every required field is checked, not only the first" {
  zone="$(copy_fixture emptyconfig)"
  project="$(project_of "$zone")"
  printf '# nothing declared\n' > "$project/.plan-xp.yml"

  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'plan_dir is absent'
  assert_output --partial 'iteration.start is absent'
  assert_output --partial 'iteration.length_days is absent'
}

@test "config: a plan_dir naming a different directory fails, naming both" {
  zone="$(copy_fixture stalezone)"
  project="$(project_of "$zone")"
  write_config "$project" docs/elsewhere

  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial "plan_dir 'docs/elsewhere'"
  assert_output --partial "$zone"
}

@test "config: a zone given as the bare declared path resolves to the project root" {
  zone="$(copy_fixture relative)"
  project="$(project_of "$zone")"
  cd "$project"

  # Invoked from inside the project with the declared path, the root is the
  # current directory. This is the ordinary way a hook calls it.
  run "$CHECK" docs/plan
  assert_success
}

@test "config: a trailing slash on the argument is not a different zone" {
  zone="$(copy_fixture trailing)"
  run "$CHECK" "$zone/"
  assert_success
}

@test "config: the config file is never parsed as a lane file" {
  zone="$(copy_fixture configscope)"
  project="$(project_of "$zone")"
  # A key the linter does not read must not become an unknown-field failure: the
  # config reader takes the fields it needs and ignores everything else.
  printf 'unrelated_key: value\n' >> "$project/.plan-xp.yml"
  run "$CHECK" "$zone"
  assert_success
}

@test "config: a stale reference under a renamed docs root is caught" {
  zone="$(copy_fixture stale)"
  project="$(project_of "$zone")"
  mv "$project/docs" "$project/_docs"
  write_config "$project" _docs/plan
  # The Amends paths still name docs/, which no longer exists.

  run "$CHECK" "$project/_docs/plan"
  assert_failure
  assert_output --partial 'Amends path does not exist: docs/reference/session-storage.md'
}

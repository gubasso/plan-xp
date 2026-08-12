#!/usr/bin/env bats
# The host binding: how the two config keys locate the project root that an
# outbound reference resolves against.
#
# These cases are the reason the keys exist. The old two-level guess is right
# only for a zone exactly two directories deep, and every case here is one the
# guess would get wrong.

setup() {
  load 'test_helper/common-setup'
  _common_setup
}

@test "config: a docs root that is not 'docs' resolves correctly" {
  zone="$(copy_fixture underscore)"
  project="$(project_of "$zone")"
  mv "$project/docs" "$project/_docs"
  write_config "$project/_docs/plan" _docs plan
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
  write_config "$project/docs/work/plan" docs work/plan

  # Every modeline is one level deeper now; the linter ignores comments, so only
  # the schema hooks would care and they do not run here.
  run "$CHECK" "$project/docs/work/plan"
  assert_success
}

@test "config: the two-level guess would get the deep case wrong" {
  zone="$(copy_fixture deepguess)"
  project="$(project_of "$zone")"
  mkdir -p "$project/docs/work"
  mv "$project/docs/plan" "$project/docs/work/plan"
  # No config: the root is guessed two levels up, landing on docs/ rather than on
  # the project root, so every Amends path fails to resolve. This is the failure
  # the keys exist to remove, asserted rather than assumed.
  rm "$project/docs/work/plan/config.yml"

  run "$CHECK" "$project/docs/work/plan"
  assert_failure
  assert_output --partial 'Amends path does not exist'
  assert_output --partial 'project root was guessed two levels up'
}

@test "config: a declared suffix that does not end the given directory fails" {
  zone="$(copy_fixture mismatch)"
  write_config "$zone" documentation work

  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial "do not end the plan directory given"
  assert_output --partial "documentation"
  assert_output --partial "work"
}

@test "config: a zone given as the bare declared suffix resolves to the project root" {
  zone="$(copy_fixture relative)"
  project="$(project_of "$zone")"
  cd "$project"

  # Invoked from inside the project with the exact declared suffix, the root is
  # the current directory. This is the ordinary way a hook calls it.
  run "$CHECK" docs/plan
  assert_success
}

@test "config: a trailing slash on the argument is not a different zone" {
  zone="$(copy_fixture trailing)"
  run "$CHECK" "$zone/"
  assert_success
}

@test "config: a missing config file warns, still exits zero, and falls back" {
  zone="$(copy_fixture noconfig)"
  rm "$zone/config.yml"

  run "$CHECK" "$zone"
  assert_success
  assert_output --partial 'project root was guessed two levels up'
}

@test "config: the config file is never parsed as a lane file" {
  zone="$(copy_fixture configscope)"
  # A key the linter does not read must not become an unknown-field failure: the
  # config reader takes exactly two scalars and ignores everything else.
  printf 'unrelated_key: value\n' >> "$zone/config.yml"
  run "$CHECK" "$zone"
  assert_success
}

@test "config: a stale reference under a renamed docs root is caught" {
  zone="$(copy_fixture stale)"
  project="$(project_of "$zone")"
  mv "$project/docs" "$project/_docs"
  write_config "$project/_docs/plan" _docs plan
  # The Amends paths still name docs/, which no longer exists.

  run "$CHECK" "$project/_docs/plan"
  assert_failure
  assert_output --partial 'Amends path does not exist: docs/reference/session-storage.md'
}

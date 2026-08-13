#!/usr/bin/env bats
# `plan next`: the line an agent reads before it does anything else.

setup() {
  load 'test_helper/common-setup'
  _common_setup
  ZONE="$(copy_fixture host)"
  export ZONE
}

@test "plan_next::prefers_doing: the topmost doing entry is the answer" {
  run "$PLAN" next "$ZONE"
  assert_success
  # The fixture has one entry in doing and two in todo, so a fallback would be
  # visible as the wrong id rather than as no output at all.
  assert_output '004  Profile Composition  2pt  docs/plan/stories/004-profile-composition.md'
}

@test "plan_next::falls_back_to_todo: an empty doing lane hands the question down" {
  # shellcheck disable=SC2016  # $schema is a literal modeline, not an expansion
  printf '%s\n' \
    '# yaml-language-server: $schema=../../../../schema/plan-lane.schema.json' \
    'lane: doing' 'stories: []' > "$ZONE/lanes/doing.yml"

  run "$PLAN" next "$ZONE"
  assert_success
  assert_output '006  Proxy Guide  1pt  docs/plan/stories/006-proxy-guide.md'
}

@test "plan_next::empty_is_zero: two empty lanes print nothing and succeed" {
  local lane
  for lane in doing todo; do
    # shellcheck disable=SC2016  # $schema is a literal modeline, not an expansion
    printf '%s\n' \
      '# yaml-language-server: $schema=../../../../schema/plan-lane.schema.json' \
      "lane: $lane" 'stories: []' > "$ZONE/lanes/$lane.yml"
  done

  run "$PLAN" next "$ZONE"
  assert_success
  assert_output ''
}

# The title is the story's H1 and lives nowhere else, so a renamed heading moves
# the answer. A title copied into the lane entry could disagree with the document
# it names, which is why the record deliberately carries none.
@test "plan_next::title_comes_from_the_story_document" {
  local story="$ZONE/stories/004-profile-composition.md"
  sed -i '1s/.*/# 004 — Renamed In The Document/' "$story"

  run "$PLAN" next "$ZONE"
  assert_success
  assert_output --partial 'Renamed In The Document'
}

# A view never gates. The record below is one the linter rejects, and the head is
# still a fact, so the line is printed and the defect reaches stderr as a note.
@test "plan_next::a_broken_record_still_has_a_head" {
  printf 'lane: nonsense\nstories: []\n' > "$ZONE/lanes/doing.yml"

  run "$PLAN" next "$ZONE"
  assert_success
  assert_output --partial '006  Proxy Guide'
  assert_output --partial 'does not match the file name'
}

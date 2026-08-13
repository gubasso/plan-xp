#!/usr/bin/env bats
# Content rules: every cross-file fact the schema cannot express.

setup() {
  load 'test_helper/common-setup'
  _common_setup
}

@test "smoke: the shipped worked example passes" {
  run "$CHECK" "$FIXTURE/docs/plan"
  assert_success
}

@test "smoke: rank-slots reports without writing" {
  run "$CHECK" --rank-slots "$FIXTURE/docs/plan"
  assert_success
  assert_output --partial 'todo.yml'
}

@test "example: a story or spike without an Example fence is rejected" {
  zone="$(copy_fixture example)"
  sed -i "/^\`\`\`console$/d; /^\`\`\`$/d" "$zone/stories/009-release-readiness.md"
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'has no fenced block'
}

@test "quotedtype: a quoted type is schema-valid and must not bypass the Example gate" {
  zone="$(copy_fixture quotedtype)"
  sed -i 's/^    type: story$/    type: "story"/' "$zone/lanes/todo.yml"
  sed -i "/^\`\`\`console$/d; /^\`\`\`$/d" "$zone/stories/009-release-readiness.md"
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'has no fenced block'
}

# Only the leading inline-code token of an Amends item is a path. An identifier
# inside the assertion that follows is prose and is not resolved.
@test "amends: inline code inside an assertion is prose, not a second path" {
  zone="$(copy_fixture amends)"
  replace_section "$zone/stories/002-secure-session-storage.md" '## Amends' \
    '- `docs/reference/session-storage.md` — the `at-rest` guarantee'
  run "$CHECK" "$zone"
  assert_success
}

# The rejection is on the path's shape, before any resolution: an absolute path
# resolves on one machine only, so it fails even when the file it names is
# present here.
@test "amendsabs: an absolute Amends path is rejected on its shape alone" {
  zone="$(copy_fixture amendsabs)"
  replace_section "$zone/stories/002-secure-session-storage.md" '## Amends' \
    "- \`$CHECK\` — the claim"
  assert_file_exist "$CHECK"
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'must be project-relative, not absolute'
}

# Relative is not the same as inside. The project root is computed by stripping
# the declared suffix, and a `..` segment walks straight back out of it — which
# would let the linter certify an outbound reference into a sibling repository,
# something the method has no expression for at all.
@test "amendsescape: an Amends path that climbs out of the project is rejected" {
  zone="$(copy_fixture amendsescape)"
  outside="$(dirname "$(project_of "$zone")")/outside.md"
  printf 'not part of the project\n' > "$outside"
  assert_file_exist "$outside"
  replace_section "$zone/stories/002-secure-session-storage.md" '## Amends' \
    '- `../outside.md` — the claim'
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'must stay inside the project'
}

# The same escape spelled so that it passes a naive leading-dot-dot check, and an
# epic held to the story's rule. The name carries no backticks: bats evaluates a
# test name as a string, and a backtick pair in one runs as a command.
@test "amendsescapemid: a parent segment anywhere in an Amends path is rejected" {
  zone="$(copy_fixture amendsescapemid)"
  outside="$(dirname "$(project_of "$zone")")/outside.md"
  printf 'not part of the project\n' > "$outside"
  replace_section "$zone/epics/014-session-hardening.md" '## Amends' \
    '- `docs/../../outside.md` — the claim'
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'must stay inside the project'
}

@test "amendsmissing: a relative Amends path that does not resolve is rejected" {
  zone="$(copy_fixture amendsmissing)"
  replace_section "$zone/stories/002-secure-session-storage.md" '## Amends' \
    '- `notes/never-written.md` — the claim'
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'Amends path does not exist'
}

# An entry is gated in the backlog long before its work runs, so the document it
# promises cannot be on disk yet. The marker is the author's statement that the
# path is an outcome rather than an input.
@test "amendsnew: a path promised as new is not required to exist" {
  zone="$(copy_fixture amendsnew)"
  replace_section "$zone/stories/002-secure-session-storage.md" '## Amends' \
    '- `notes/never-written.md` — new: the claim'
  assert_file_not_exist "$(project_of "$zone")/notes/never-written.md"
  run "$CHECK" "$zone"
  assert_success
}

# The exemption defers the existence check and suspends nothing else. A shape a
# machine can reject from the string alone is rejected with the marker present.
@test "amendsnewabs: the marker does not exempt a path from the shape rules" {
  zone="$(copy_fixture amendsnewabs)"
  replace_section "$zone/stories/002-secure-session-storage.md" '## Amends' \
    "- \`$CHECK\` — new: the claim"
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'must be project-relative, not absolute'
}

# The marker opens the assertion and nowhere else, so a document whose assertion
# happens to discuss something new is still a path that has to resolve.
@test "amendsnewlate: new later in an assertion is prose, not the marker" {
  zone="$(copy_fixture amendsnewlate)"
  replace_section "$zone/stories/002-secure-session-storage.md" '## Amends' \
    '- `notes/never-written.md` — the new: claim'
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'Amends path does not exist'
}

@test "duplicate: one id owns one story file" {
  zone="$(copy_fixture duplicate)"
  cp "$zone/stories/002-secure-session-storage.md" "$zone/stories/002-typo.md"
  run "$CHECK" "$zone"
  assert_failure
}

@test "question: a question that blocks nothing is not invisible" {
  zone="$(copy_fixture question)"
  printf '\n## Q-005 — Unanchored?\n\nRaised: 2026-08-02 with no target.\n' \
    >> "$zone/open-questions.md"
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'has no Blocks: line'
}

@test "doinggate: a story in a work lane may not outrun its dependencies" {
  zone="$(copy_fixture doinggate)"
  sed -i 's/needs: \["002"\]/needs: ["006"]/' "$zone/lanes/doing.yml"
  run "$CHECK" "$zone"
  assert_failure
}

@test "selfneed: a story that needs itself is rejected" {
  zone="$(copy_fixture selfneed)"
  sed -i 's/needs: \["009"\]/needs: ["013"]/' "$zone/lanes/backlog.yml"
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'needs itself'
}

# A genuine two-node cycle, which the self-need case above cannot exercise: 013
# already needs 009, so pointing 009 back at 013 closes the loop.
@test "cycle: a dependency cycle across two lanes is reported" {
  zone="$(copy_fixture cycle)"
  sed -i 's/needs: \["006"\]/needs: ["013"]/' "$zone/lanes/todo.yml"
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'dependency cycle'
}

@test "epicmissing: an epic id naming no document is rejected" {
  zone="$(copy_fixture epicmissing)"
  rm "$zone/epics/014-session-hardening.md"
  run "$CHECK" "$zone"
  assert_failure
}

@test "epictypo: a mistyped epic id is a dangling reference, never a second epic" {
  zone="$(copy_fixture epictypo)"
  sed -i 's/epic: "014"/epic: "015"/' "$zone/lanes/backlog.yml"
  run "$CHECK" "$zone"
  assert_failure
}

@test "epicunnamed: an epic file without an id prefix cannot be resolved" {
  zone="$(copy_fixture epicunnamed)"
  mv "$zone/epics/014-session-hardening.md" "$zone/epics/session-hardening.md"
  run "$CHECK" "$zone"
  assert_failure
}

@test "epiccollision: an epic may not reuse the id of a story entry" {
  zone="$(copy_fixture epiccollision)"
  mv "$zone/epics/014-session-hardening.md" "$zone/epics/009-session-hardening.md"
  sed -i 's/epic: "014"/epic: "009"/' "$zone"/lanes/*.yml
  run "$CHECK" "$zone"
  assert_failure
}

@test "epicdupe: two documents claiming one id make the reference ambiguous" {
  zone="$(copy_fixture epicdupe)"
  cp "$zone/epics/014-session-hardening.md" "$zone/epics/014-other-name.md"
  run "$CHECK" "$zone"
  assert_failure
}

# The path it names is under the fixture project's own tree and assumes nothing
# about which kind of document would have lived there, which is the point: what
# is checked is that a path resolves, and nothing else about it.
@test "epicamends: an epic's Amends paths are held to the story's check" {
  zone="$(copy_fixture epicamends)"
  replace_section "$zone/epics/014-session-hardening.md" '## Amends' \
    '- `notes/never-written.md` — the storage format'
  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'Amends path does not exist'
}

@test "epicdraft: an epic no entry carries is a first draft, not an orphan" {
  zone="$(copy_fixture epicdraft)"
  sed -i '/^    epic: "014"$/d' "$zone"/lanes/*.yml
  run "$CHECK" "$zone"
  assert_success
}

@test "epicclosed: completion is derived, so a finished epic is never reported" {
  zone="$(copy_fixture epicclosed)"
  sed -i '/^    epic: "014"$/d' "$zone/lanes/backlog.yml"
  run "$CHECK" "$zone"
  assert_success
}

@test "noepics: a record with no epic and no epics directory still passes" {
  zone="$(copy_fixture noepics)"
  sed -i '/^    epic: "014"$/d' "$zone"/lanes/*.yml
  rm -r "$zone/epics"
  run "$CHECK" "$zone"
  assert_success
}

# The summary is bounded entirely by the schema, so three of these four cases ask
# check-jsonschema rather than the linter. The fourth is the linter's whole share
# of the field: it records it and judges none of it.

@test "summary_required: an entry with no summary fails the schema" {
  zone="$(copy_fixture nosummary)"
  sed -i '/^    summary: /d' "$zone/lanes/doing.yml"

  run schema_check "$zone/lanes/doing.yml"
  assert_failure
  assert_output --partial 'summary'
}

@test "summary_cap: a summary of 401 characters fails and one of 400 passes" {
  zone="$(copy_fixture cap)"

  write_summary "$zone/lanes/doing.yml" "$(head_chars 400)"
  run schema_check "$zone/lanes/doing.yml"
  assert_success

  write_summary "$zone/lanes/doing.yml" "$(head_chars 401)"
  run schema_check "$zone/lanes/doing.yml"
  assert_failure
}

# A two-line summary is refused whichever way it is spelled, and the two
# spellings are caught by different halves of the split. A literal block keeps
# its newline, so the schema's pattern rejects the value. A folded block collapses
# to one line the schema accepts, and is refused a step earlier: the continuation
# line is not in the canonical subset the linter parses. Asserting only the first
# would leave the shape a writer actually reaches for untested.
@test "summary_single_line: a summary spanning two lines is refused, either spelling" {
  zone="$(copy_fixture twoline)"

  block_summary "$zone/lanes/doing.yml" '|-'
  run schema_check "$zone/lanes/doing.yml"
  assert_failure

  zone="$(copy_fixture twolinefolded)"
  block_summary "$zone/lanes/doing.yml" '>-'
  run schema_check "$zone/lanes/doing.yml"
  assert_success

  run "$CHECK" "$zone"
  assert_failure
  assert_output --partial 'not in canonical form'
}

@test "summary_accepted: the linter reports no unknown-field error for a summary" {
  zone="$(copy_fixture accepted)"
  run "$CHECK" "$zone"
  assert_success
  refute_output --partial "unknown field 'summary'"
}

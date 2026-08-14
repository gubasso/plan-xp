#!/usr/bin/env bats
# The adoption journey, end to end, against an installation.
#
# Every other file in this suite drives the checkout. This one installs into a
# temporary prefix and drives that, because an install is where a stranger's
# project meets this program: the layout differs from the checkout's, the payload
# is somewhere else, and a journey that quietly exercised the source tree would
# prove the one thing this file exists to rule out.
#
# PREFIX alone, never DESTDIR. A staged manifest records unstaged paths, so a
# symmetric uninstall would have to be handed the same stage; install.bats
# already covers staging, and this file is the seam between install and use.

setup_file() {
  load 'test_helper/common-setup'
  _common_setup

  # The state of the checkout before the journey touched anything, so the case
  # that asserts nothing escaped compares against what was already there rather
  # than demanding a pristine tree. A contributor with staged work, which is
  # every contributor at the moment pre-commit runs, would otherwise fail here
  # for a reason that has nothing to do with the journey.
  #
  # Taken ahead of the install, because the install is the journey's first leg
  # and a baseline captured after it would absorb anything that leg wrote into
  # the checkout.
  CHECKOUT_BEFORE="$(git -C "$PROJECT_DIR" status --porcelain)"
  export CHECKOUT_BEFORE

  PREFIX_DIR="$BATS_FILE_TMPDIR/prefix"
  env PREFIX="$PREFIX_DIR" DESTDIR= "$PROJECT_DIR/install.sh" > /dev/null 2>&1
  export PREFIX_DIR
}

setup() {
  load 'test_helper/common-setup'
  _common_setup

  # Everything is driven through the installed prefix, and it goes first on PATH
  # so `command -v plan` answers with it. Every invocation below is by absolute
  # path anyway: a contributor's older plan-xp earlier on PATH must not be able
  # to answer for this one.
  PATH="$PREFIX_DIR/bin:$PATH"
  HOST="$BATS_TEST_TMPDIR/adopting-project"
  mkdir -p "$HOST"
  export PATH HOST
}

init() { # init <args...>
  "$PREFIX_DIR/bin/plan" init --root "$HOST" --plan-dir docs/plan \
    --iteration-start 2026-08-17 "$@"
}

@test "journey::the_installed_plan_is_on_path" {
  run command -v plan
  assert_success
  assert_output "$PREFIX_DIR/bin/plan"

  run "$PREFIX_DIR/bin/plan" version
  assert_success
  assert_output "$(tr -d '[:space:]' < "$PROJECT_DIR/VERSION")"
}

@test "journey::init_produces_a_valid_zone" {
  run init
  assert_success
  assert_output --partial 'self-check: ok'

  run "$PREFIX_DIR/bin/plan" validate "$HOST/docs/plan"
  assert_success
  assert_line 'ok: 0 stories, 0 epics, 0 open questions'
}

# Discovered from the installed payload rather than enumerated. A list here would
# go on naming the files it was written with and report green when the payload
# gains a member the scaffold does not emit.
@test "journey::the_payload_arrives_whole" {
  init > /dev/null

  local payload="$PREFIX_DIR/share/plan-xp/init" member found=0
  while IFS= read -r member; do
    assert_file_exist "$HOST/docs/plan/${member#"$payload/"}"
    found=$((found + 1))
  done < <(find "$payload" -maxdepth 1 -type f -name '*.md'
    find "$payload/lanes" -maxdepth 1 -type f -name '*.yml')

  # A discovery that selected nothing would pass for the wrong reason: five lane
  # files and the zone's own documents are the least the payload can hold.
  [ "$found" -ge 6 ] || fail "found only $found payload member(s); the discovery is wrong"
}

# The method document is what an agent in an adopting project reads, and this is
# the only case that treats it as instructions rather than as a file. The story
# below is written the way it teaches: the fixed heading sequence, a fenced block
# under Example, and a lane entry whose id and slug match the filename.
@test "journey::the_taught_story_passes" {
  init > /dev/null
  journey_write_story

  run "$PREFIX_DIR/bin/plan" validate "$HOST/docs/plan"
  assert_success
  assert_line 'ok: 1 story, 0 epics, 0 open questions'
}

@test "journey::next_names_the_first_story" {
  init > /dev/null
  journey_write_story

  run "$PREFIX_DIR/bin/plan" next "$HOST/docs/plan"
  assert_success
  assert_output '001  Read The Session Log  2pt  docs/plan/stories/001-read-the-session-log.md'
}

# The one assertion in the suite that would catch a writer escaping its sandbox.
# Every leg above ran against a temporary prefix and a temporary project, so the
# checkout must look exactly as it did before the file started.
@test "journey::the_checkout_is_untouched" {
  init > /dev/null
  journey_write_story
  "$PREFIX_DIR/bin/plan" validate "$HOST/docs/plan" > /dev/null
  "$PREFIX_DIR/bin/plan" next "$HOST/docs/plan" > /dev/null

  assert_equal "$(git -C "$PROJECT_DIR" status --porcelain)" "$CHECKOUT_BEFORE"
}

# The uninstall removes the program, not the project that adopted it. A record is
# the adopting project's own file from the moment it lands, and nothing in this
# tooling may reach back into it.
@test "journey::uninstall_spares_the_host" {
  init > /dev/null
  journey_write_story

  local prefix="$BATS_TEST_TMPDIR/prefix"
  env PREFIX="$prefix" DESTDIR= "$PROJECT_DIR/install.sh" > /dev/null 2>&1
  assert_file_executable "$prefix/bin/plan"

  run env PREFIX="$prefix" DESTDIR= "$PROJECT_DIR/uninstall.sh"
  assert_success
  assert_file_not_exist "$prefix/bin/plan"
  assert_file_not_exist "$prefix/libexec/plan-xp/plan-lint"

  assert_file_exist "$HOST/.plan-xp.yml"
  assert_file_exist "$HOST/docs/plan/lanes/todo.yml"
  assert_file_exist "$HOST/docs/plan/stories/001-read-the-session-log.md"
}

# A story written as the emitted method teaches, and its lane entry. Nothing here
# reads the checkout: the shape comes from the document that shipped into the
# host, which is the whole claim this file is testing.
journey_write_story() {
  cat > "$HOST/docs/plan/stories/001-read-the-session-log.md" << 'STORY'
# 001 — Read The Session Log

## Goal

An operator sees what a session did without opening the file it wrote.

## Example

```console
$ app log --last
2026-08-17  started  ok
```

## Core

One reader over the log the session already writes.

## In scope

- The last session, which is the one anybody asks about.

## Out of scope

- Filtering, which is a second story once the reader exists.

## Governed by

- `docs/plan/charter.md` — what this project is for.

## Amends

None.

## Acceptance

- The last session is printed — `log::prints_the_last_session`.

## Tasks

- [ ] Write the reader.

## Rabbit holes

- Paging the whole log — escape: the last session is what was asked for.

## Done when

The named test passes and the reader is documented.

## Revisions

None.
STORY

  cat > "$HOST/docs/plan/lanes/todo.yml" << 'LANE'
lane: todo
stories:

  - id: "001"
    slug: read-the-session-log
    type: story
    points: 2
    summary: "Prints what the last session did, read from the log it already writes, so an operator answers the question without opening a file."
    needs: []
LANE
}

# 018 — `plan init` Scaffolds a Zone

## Goal

A project gets a validated plan zone from one command, and the command supplies no path it was not
given.

## Example

The non-interactive form is the one a test and a scripted adoption use; the interactive form asks the
one question and nothing else.

```console
$ plan init --plan-dir docs/plan --iteration-start 2026-08-17
wrote   .plan-xp.yml
wrote   docs/plan/
wrote   docs/plan/lanes/
wrote   docs/plan/README.md
wrote   docs/plan/AGENTS.md
wrote   docs/plan/charter.md
wrote   docs/plan/open-questions.md
wrote   docs/plan/lanes/backlog.yml
wrote   docs/plan/lanes/closed.yml
wrote   docs/plan/lanes/doing.yml
wrote   docs/plan/lanes/review.yml
wrote   docs/plan/lanes/todo.yml
wrote   docs/plan/stories/
schemas: /home/you/.local/share/plan-xp/schema
templates: /home/you/.local/share/plan-xp/init/templates
self-check: ok

$ plan init --plan-dir docs/plan
exists  .plan-xp.yml
exists  docs/plan/
exists  docs/plan/README.md
self-check: ok
$ echo $?
0

$ plan init < /dev/null
plan: init: no plan directory given and stdin is not a terminal; pass --plan-dir <path>
$ echo $?
2
```

Today the same result is steps 2 through 5 of the adoption guide, transcribed by hand, and nothing
ever checks that the copied files make a zone the linter accepts.

## Core

Create-only. A path is written when it does not exist and is otherwise reported and left alone, every
destination is checked before the first byte, and the emitted zone is validated by the linter that
ships beside the command.

## In scope

- The verb, as `plan init [--root DIR] [--plan-dir PATH] [--iteration-start DATE] [--markdownlint]
  [--print-hooks] [--dry-run]`. The root is `--root` or the working directory, and nothing is
  discovered.
- `.plan-xp.yml` at the root, in the shape 005 lands: `plan_dir`, `iteration.start`, and
  `iteration.length_days`.
- The zone: `README.md`, `charter.md`, `open-questions.md`, `AGENTS.md`, all five lane files, and an
  empty `stories/`.
- The question, asked only when `--plan-dir` is absent and stdin is a terminal, naming `docs/plan` as
  an example and offering no pre-filled answer. An empty answer re-asks.
- Absent `--plan-dir` with no terminal is exit 2, because the value has to come from somewhere and
  there is nowhere left to get it.
- `--iteration-start` defaults to the day the command runs, which is the one non-deterministic thing
  it does, which is why the flag exists.
- The self-check runs the sibling `check-plan` on what was written, and reports the check as skipped
  and why when the sibling is absent.
- `--markdownlint` writes the two shape configs, reports a failure when a discovered markdownlint
  config names MD043, and prints the two hook entries that make the configs into gates. All three
  together or none.
- `--print-hooks` writes the pre-commit fragment to stdout with the zone substituted, so it composes
  with a redirect and can be re-run against a zone that already exists.
- `--dry-run` reports every line it would write and writes nothing.
- The placeholder question moves out of `share/init/open-questions.md` into
  `share/init/templates/question.md`, because its bracketed `Blocks:` ids make a fresh zone fail the
  linter.
- The `yaml-language-server` modelines are dropped from what is emitted, and where the schemas live
  is printed instead. The path is per-machine and the adopting project commits the file.

## Out of scope

- A `--force`, or any overwrite. A charter someone wrote is not recoverable through this tool, so the
  escape is `rm` and a re-run, done deliberately.
- Writing to a file the command did not create, in any mode. The host's agent file and its
  `.pre-commit-config.yaml` are read at most, and what belongs in them is printed.
- Creating `epics/`, or a first story. Both are earned, and an invented one would have to be deleted
  before it could be believed.
- Walking up for `.plan-xp.yml`. That is 017, and a walk here would let the command write into a
  parent project by surprise.
- Building in a temporary directory and renaming. A cross-filesystem rename is not atomic, and the
  preflight is where the honesty is.
- `plan validate` as the self-check. It does not exist until 004, and depending on it would put this
  story behind the whole verb frame.

## Governed by

- `docs/decisions/ADR-0020-the-scaffold-writes-only-what-it-creates.md` — the four guarantees this
  writer carries, and which of ADR-0004's do not transfer.
- `docs/explanation/host-integration.md` — the single assumption about a host, which is what bounds
  every path this verb may touch.
- `docs/explanation/command-surface.md` — the frame, source-on-dispatch, the three exit codes, and
  the stdout-for-data split the printed fragments rely on.
- `docs/reference/plan-zone-layout.md` — what a zone holds, and which members are created only when
  they are earned.
- `docs/guides/gating-heading-shapes.md` — the MD043 precondition, and why a shape config without its
  hook entry is a gate that is not one.

## Amends

- `docs/guides/adopting-plan-xp.md` — steps 2 through 5 become one command, and the two remaining
  steps say what is printed for a person to place.
- `docs/guides/gating-heading-shapes.md` — the copy becomes `--markdownlint`, and the substitution
  becomes `--print-hooks`.
- `docs/explanation/command-surface.md` — `init` joins the shipped verbs and leaves the unimplemented
  set.
- `docs/explanation/host-integration.md` — the one file plan-xp writes outside the zone, and what it
  will never touch.
- `docs/reference/diagnostics.md` — `init` joins the modes table with its exit codes and its skipped
  self-check.
- `docs/reference/plan-zone-layout.md` — what `init` creates, and that `epics/` still is not among it.
- `man/plan.1.scd` — `init` leaves the unimplemented list and gains its flags.
- `completions/plan.bash` — the flags complete, and `--plan-dir` and `--root` complete a directory.
- `README.md` — the shipped verb list.

## Acceptance

- A non-interactive run produces a zone `check-plan` accepts — `plan_init::emits_a_valid_zone`.
- Every payload member is emitted, discovered from the payload rather than enumerated —
  `plan_init::emits_the_whole_payload`.
- A second run writes nothing and exits 0 — `plan_init::is_create_only`.
- A zone missing one lane file gains exactly that file — `plan_init::fills_a_partial_zone`.
- An existing `.plan-xp.yml` naming a different `plan_dir` exits 1 naming both —
  `plan_init::refuses_a_conflicting_config`.
- No `--plan-dir` with stdin closed exits 2 — `plan_init::requires_a_plan_dir_without_a_tty`.
- An absolute `--plan-dir`, and one carrying `..`, each exit 2 — `plan_init::rejects_an_unsafe_path`.
- `--dry-run` leaves the tree unchanged — `plan_init::dry_run_writes_nothing`.
- A missing sibling `check-plan` reports the self-check as skipped rather than passing silently —
  `plan_init::reports_a_skipped_self_check`.
- `--markdownlint` on a host whose markdownlint config names MD043 exits 1 —
  `plan_init::refuses_a_conflicting_md043`.
- `plan help` lists `init`, and it does not appear in the unimplemented set —
  `plan_cli::help_matches_build`.

## Tasks

- [ ] Split the placeholder question out of the payload and re-point the guide that copies it.
- [ ] Write `libexec/commands/cmd_init.sh`: preflight, the question, the writes, the self-check.
- [ ] Write the bats cases.
- [ ] Narrow `plan_cli::every_shipped_verb_dispatches` from exiting 0 to not reporting an unknown
      command, because a verb with no arguments succeeding was only ever true of `help` and
      `version`.
- [ ] Move ADR-0020 from `Proposed` to `Accepted`.

## Rabbit holes

- Merging the hook fragment into the host's `.pre-commit-config.yaml` — escape: print it. The runtime
  is bash, coreutils, grep, sed, and awk on purpose, and a naive append destroys comment placement in
  a file the host reviews on every change.
- Making the summary pretty — escape: `printf`. The renderers are 007 and no panel is being drawn.
- Generalising the preflight for `doctor` — escape: it lives in `cmd_init.sh` until 008 has a second
  consumer to shape it against.
- Prompting for anything but the plan directory — escape: one question. Every other value has a
  correct answer that is not a path.

## Done when

`plan init` run in an empty project produces a zone `check-plan` accepts, a second run over it writes
nothing, every path it wrote is one it created, and the adoption guide names one command where it
named four steps.

## Revisions

- 2026-08-13: the report is one line per path rather than brace-grouped by directory, and `--dry-run`
  reports `would` where a writing run reports `wrote`. Grouping hides which of the two happened to
  each destination, which is the only thing a create-only writer's report is for.

# 026 — `plan move` Commits the Transition

## Goal

A lane change lands as its own commit, with a message derived from the transition, so the history
gains one readable entry per planning decision instead of a planning diff riding along with code.

## Example

```console
$ plan move 013 --to review
docs/plan/lanes/doing.yml    -1 entry
docs/plan/lanes/review.yml   +1 entry
docs/plan/journal/013.tsv    +1 event  doing -> review
[develop 4f2a1c8] docs(plan): move 013 plan-flow from doing to review
 3 files changed, 8 insertions(+), 7 deletions(-)

$ plan move 013 --to closed --outcome done
[develop 9b31e0d] docs(plan): close 013 plan-flow as done

$ plan move 013 --to doing --no-commit
docs/plan/journal/013.tsv    +1 event  review -> doing
not committed
```

Today the record change is committed by whoever remembers, worded however they choose, usually
alongside the work it describes.

## Core

The message is a function of the transition and nothing else, so the same move always produces the
same message and a reader learns one shape.

The commit carries the paths `move` wrote and no others. Work already staged in the index is neither
included nor disturbed, because a tool that quietly commits somebody's unrelated staging is a tool
they stop running.

## In scope

- The two message shapes, both Conventional Commits:

  ```text
  <type>(<scope>): move <id> <slug> from <from> to <to>
  <type>(<scope>): close <id> <slug> as <outcome>
  ```

  Every token comes from the transition or the entry. There is no body and no trailer: a trailer
  restating the event would be a second store of the line the journal already holds.
- `type` and `scope` come from a `commit` block in `.plan-xp.yml`, and neither has a default. A
  project's commit convention is the project's, and a value guessed on its behalf is a value nobody
  can be wrong about.
- The block is optional, and its absence is not a default. Without it `move` writes the record,
  reports what it wrote, and commits nothing — which is also what `--no-commit` does for a project
  that has one.
- The commit names the paths `move` wrote, so it is those paths that are committed regardless of what
  the index holds.
- The project's own hooks run. A generated message that only passes because verification was skipped
  is a message that fails the first time a person writes one by hand.
- The refusals, all before the write for the same reason `move`'s other checks are: a `commit` block
  in a directory that is not a work tree; a merge, rebase, or cherry-pick in progress; and staged
  changes already sitting on the paths this transition will write, which would make the commit carry
  an edit nobody described.
- ADR-0025, recording that the transition commit is generated rather than composed, and that its
  configuration is opt-in for the same reason the two path keys have no defaults.

## Out of scope

- Pushing, tagging, or touching a remote. `move` is local.
- A configurable message template. One shape is what makes the history greppable; a template makes
  every project's history a different format for no gain in what it says.
- Amending or squashing an earlier transition commit. The commit is a record of an act, and rewriting
  it would put the history back in the business of being wrong.
- Committing anything else in the same invocation, including a story document the same session wrote.
  The transition is the unit.
- `--no-verify`. A project that cannot pass its own hooks has a problem this verb must not hide.
- Signing configuration. Whatever `git commit` already does for the caller is what happens.

## Governed by

- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the event is the record of
  when; the commit is how that record travels, and is not a second copy of it.
- `docs/decisions/ADR-0006-plan-parameters-live-in-a-validated-config-file.md` — a parameter a tool
  needs and the record cannot supply lives in the config, under a schema that rejects an unknown key.
- `docs/plan/charter.md` — the no-go against a value guessed on a project's behalf, which is why the
  block is opt-in and its two keys are required inside it.
- `docs/explanation/host-integration.md` — the bound on what plan-xp may assume, which is why a
  project that declares no `commit` block is a project this verb still serves.
- `docs/reference/config.md` — the key shape, and the rule that every key is required.
- `docs/plan/stories/025-plan-move.md` — the write this commit follows, and the report it extends.

## Amends

- `docs/decisions/ADR-0025-the-transition-commit-is-generated.md` — new: the message is derived from
  the transition, and the configuration that enables it is opt-in.
- `share/schema/plan-config.schema.json` — the `commit` block, with `type` and `scope` required
  inside it and `additionalProperties: false` as everywhere else.
- `docs/reference/config.md` — the block, its two keys, and what absence means.
- `.plan-xp.yml` — this project declares `docs` and `plan`, so its own moves commit.
- `share/example/.plan-xp.yml` — the worked example declares the block.
- `docs/reference/diagnostics.md` — `--no-commit`, and the three refusals.
- `man/plan.1.scd` — the flag and the message shapes.
- `completions/plan.bash` — the flag.

## Acceptance

- A move produces exactly the documented subject line — `plan_commit::message_is_deterministic`.
- The same transition run twice from the same state produces the same message —
  `plan_commit::message_is_a_function_of_the_transition`.
- The generated message passes this project's Conventional Commits gate —
  `plan_commit::passes_committed`.
- The commit contains only the paths `move` wrote — `plan_commit::commits_only_what_it_wrote`.
- An unrelated staged change is still staged, and uncommitted, afterwards —
  `plan_commit::leaves_the_index_alone`.
- Staged changes on a path this transition writes are refused before anything is written —
  `plan_commit::refuses_conflicting_staging`.
- A merge in progress is refused — `plan_commit::refuses_mid_merge`.
- No `commit` block means the record is written and nothing is committed —
  `plan_commit::absent_block_writes_only`.
- `--no-commit` writes the record, reports it, and commits nothing — `plan_commit::no_commit_flag`.
- A `commit` block outside a work tree exits non-zero and writes nothing —
  `plan_commit::requires_a_work_tree`.

## Tasks

- [ ] Add the `commit` block to the config schema and the config reference.
- [ ] Generate the two message shapes from the transition.
- [ ] Implement the three refusals inside `move`'s existing preflight.
- [ ] Commit the written paths, with the project's hooks running.
- [ ] Add `--no-commit` to the verb, the completion, and the man page.
- [ ] Write ADR-0025.
- [ ] Write the cases, including one that stages an unrelated file first.

## Rabbit holes

- Adding a body or a trailer carrying the event — escape: the journal line is the record, and a
  trailer would be a copy of it that a rebase can separate from it.
- Staging with `git add` and committing the index — escape: that sweeps up whatever the caller had
  staged; name the paths on the commit instead.
- Making the message configurable to satisfy a project whose convention differs — escape: that
  project omits the block, and `--no-commit` is the per-invocation form of the same answer.
- Passing `--no-verify` because the project's own hook rejected a generated message — escape: the
  hook is right and the generator is wrong; that is what the acceptance case exists to catch.
- Falling back to a default type and scope when the block is absent — escape: absent means do not
  commit, which is a behaviour, not a missing value.

## Done when

Every lane change made by `move` in a project that opted in is one commit whose message a reader can
predict from the transition, no commit carries a path the transition did not write, and a project
that opted out is served identically minus the commit.

## Revisions

None.

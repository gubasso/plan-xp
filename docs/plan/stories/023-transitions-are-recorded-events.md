# 023 — Transitions Are Recorded Events, Not Commits

## Goal

The choice to state a transition in the record rather than infer it from git is written down, with
the options it beat and the outside evidence behind it, before any code assumes it.

## Example

```text
docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md
docs/decisions/ADR-0023-the-transition-journal-lives-in-the-plan-zone.md
docs/decisions/ADR-0024-a-transition-journal-is-one-stream-per-entry.md
```

Today `docs/plan/charter.md` forbids a second store of anything repository history holds, and story
013 reads three measures out of that history. One of the two has to give, and nothing on disk says
which.

## Core

Three decisions, each in its own record, each naming the option it beat. The charter clause that
made the git-derived design look mandatory is corrected in the same change, because a decision that
contradicts a standing no-go is a decision nobody can act on.

## In scope

- ADR-0022, the decision that a lane transition is stated by the record. It carries the three
  independent failures of the alternative: a commit-per-transition workflow cannot be enforced,
  because `pre-commit` is bypassed by `--no-verify` and a server hook requires owning every receiving
  server; a squash merge collapses `todo`, `doing`, `review`, `doing`, `review` into a single diff
  reading `todo` to `review`, which no parser can undo; and requiring a git practice of an adopting
  project is an assumption larger than the one `docs/explanation/host-integration.md` permits.
- ADR-0023, the decision that the journal is committed inside the plan zone. It carries the rejection
  of a per-user location against ADR-0016's clean-clone test, and the one thing an XDG path may still
  hold: a disposable cache or deliberately personal telemetry, never a validation fact.
- ADR-0024, the decision that a journal is one append-only stream per entry. It carries the merge
  arithmetic: a single shared file conflicts on every concurrent transition, a per-entry stream
  conflicts only when two branches move the same entry, and that is the case where a person should
  look anyway.
- The charter correction. The no-go becomes a rule about the record and the filesystem. It stops
  naming repository history, which is an external store that a rebase rewrites, a squash deletes, and
  a shallow clone does not carry — and is therefore not a store this method may lean on.
- The outside evidence, carried as substance rather than as links. Fossil is a version control system
  whose ticket system lives in the same repository as the source, and it stamps every ticket change
  artifact with its own timestamp and replays them in timestamp order rather than in check-in order.
  git-bug makes `Time()` part of its operation interface, so an operation carries when it happened
  rather than reading it off the enclosing commit. towncrier rejects both reading git history and
  appending to one shared file, in one sentence, for the two reasons this decision rejects them.
  Taskwarrior's `entry`, `start`, and `end` fields are single-valued and therefore need a separate
  log for accumulated active time, which is the evidence that scalar fields cannot hold a repeated
  transition.
- The citations for that evidence, each as further reading beside the claim it supports:
  `https://fossil-scm.org/home/doc/tip/www/bugtheory.wiki`,
  `https://fossil-scm.org/home/doc/trunk/www/fileformat.wiki`,
  `https://github.com/git-bug/git-bug`, `https://github.com/twisted/towncrier`,
  `https://github.com/GothenburgBitFactory/taskwarrior/blob/develop/doc/devel/rfcs/task.md`,
  `https://git-scm.com/docs/git-rebase`, and `https://docs.github.com/en/rest/issues/timeline`.
- Story 013 rewritten around the journal, and story 014 re-pointed at it, so the record stops holding
  two incompatible plans for the same three measures.
- Q-002 removed. It asks how a git-derived measure degrades on a shallow clone, and this decision
  removes the premise rather than answering the question.

## Out of scope

- Rewriting ADR-0002 or ADR-0004. An accepted record's body is frozen, and both remain correct: this
  decision is bounded by the first and does not cross the line the second draws.
- Specifying the event format. That is 024, and a decision that also specifies a format is a decision
  a reader cannot disagree with one half of.
- Any code. Nothing in this story is executable, which is why it is a chore.
- A decision about the commit `move` writes. That lands with the behaviour, in 026.
- Copying the research record into the repository verbatim. The claims that bear on the decision come
  in; a transcript of how they were found is archaeology.

## Governed by

- `docs/plan/charter.md` — the no-go this story corrects, and the pillars every option is judged
  against.
- `docs/decisions/ADR-0002-the-plan-record-is-lane-files.md` — the second-store argument, which is
  structural: the filename is the lane and the position is the rank, so neither can drift.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — the clean-clone test that decides
  ADR-0023.
- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the sentence about lane membership
  being a human decision, which ADR-0022 must leave standing.
- `docs/explanation/host-integration.md` — the single assumption about a host, which is what makes a
  required git workflow a violation rather than a preference.
- `docs/plan/stories/013-plan-flow.md` — the three measures, their definitions, and the rabbit hole
  about a number that is wrong and looks right.
- `AGENTS.md` — the rule that borrowed knowledge arrives as substance and the link stays a citation.

## Amends

- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — new: the instant is stated by
  the tool that performs the move, and git witnesses it rather than sourcing it.
- `docs/decisions/ADR-0023-the-transition-journal-lives-in-the-plan-zone.md` — new: the events travel
  with the record they describe, so a clone carries the project's history of itself.
- `docs/decisions/ADR-0024-a-transition-journal-is-one-stream-per-entry.md` — new: one file per
  entry, and the merge arithmetic that decides it against one shared log.
- `docs/plan/charter.md` — the second-store no-go stops naming repository history.
- `docs/plan/stories/013-plan-flow.md` — the three measures read the journal, and the shallow-clone
  degradation is replaced by the reason it no longer arises.
- `docs/plan/stories/014-the-aging-chart.md` — the source of the ages it draws.
- `docs/plan/lanes/backlog.yml` — 013 gains its dependency on the writer, and its summary says where
  the measures come from.
- `docs/plan/open-questions.md` — Q-002 goes.

## Acceptance

- Each of the three records carries exactly one `Status` line and is at or below 350 words —
  `method::adr_shape`.
- The charter no-go names the record and the filesystem and not repository history —
  `rg 'repository history' docs/plan/charter.md` returns nothing.
- Every claim in the three records that came from outside carries its citation beside it, and no
  citation is a prerequisite for understanding the record — reviewed, and stated as a review
  responsibility.
- Every URL in the three records resolves — the `lychee-system` hook at `pre-push`.
- No open question names 013 or 014 — `plan validate` reports no stale question, and
  `rg '013|014' docs/plan/open-questions.md` returns nothing.
- 013 names no measure derived from commit metadata — `rg 'shallow|history' docs/plan/stories/013-plan-flow.md`
  returns nothing outside the word `journal`.
- The record still validates after the rewrite — the `plan-linter-self` hook.

## Tasks

- [ ] Write ADR-0022 with the three failures of the git-derived option.
- [ ] Write ADR-0023 with the clean-clone rejection and the one legitimate XDG use.
- [ ] Write ADR-0024 with the merge arithmetic for the three shapes.
- [ ] Correct the charter no-go.
- [ ] Rewrite 013 and re-point 014.
- [ ] Update 013's lane entry: `needs` gains the writer, and the summary says the journal.
- [ ] Remove Q-002.

## Rabbit holes

- Writing one long record covering all three decisions — escape: one decision per file is the rule,
  and the three are separable because a reader can accept the first and argue the third.
- Letting an ADR grow past 350 words to fit the evidence — escape: an ADR carries the claim and its
  citation; the mechanism and the full comparison belong on the subsystem page 024 lands.
- Amending ADR-0002 because it seems to forbid this — escape: it forbids a second store of a fact the
  record already holds, and no file holds a transition time. The clause that actually blocks this is
  in the charter, and the charter is not frozen.
- Editing 013 into a story about the journal format — escape: 013 stays a story about three measures
  and where it reads them from.

## Done when

The three decisions are accepted records with their evidence and citations, the charter no longer
contradicts them, and no story or open question in the record still plans to read a measure out of
commit metadata.

## Revisions

None.

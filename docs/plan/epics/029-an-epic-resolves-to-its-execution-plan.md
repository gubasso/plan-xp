# 029 — An Epic Resolves to Its Execution Plan

## Goal

A person or an agent names one epic and receives its execution plan — the stories that serve it, the
order the dependency graph imposes, what is startable now, and where each story document is — as
terminal output, as a parseable format, and as a file a session can be pointed at.

## Example

Today membership is a grep, the order is reconstructed by eye across five lane files, and neither is
in a form a working session can be handed.

```console
$ plan epic 029
029  an-epic-resolves-to-its-execution-plan   0/17 pts   7 open

eligible now
  030  chore  2  backlog  the-machine-format-and-the-cached-plan
  031  story  3  backlog  the-record-library-answers-eligibility-and-order

blocked
  032  story  3  backlog  needs 007 030 031     007 serves 001
  033  story  3  backlog  needs 032

$ plan epic 029 --json --write
/home/you/.cache/plan-xp/plan-xp/epic-029.json
```

The second call writes the same answer the first one printed. A session reads that path, works the
one story it took, and asks again.

## Core

The plan is derived on every call and stored nowhere. Membership is searched from the entries,
ordering comes from `needs`, and the epic gains no power to sequence: what the verb reports is the
graph's order under a filter, never an order the epic asserts.

A plan that cannot be executed is not a plan. A member's prerequisite that serves another epic or
none is part of the answer and is marked as outside the epic, never omitted.

## Out of scope

- Any member list written into the epic document. Membership runs from the entry to the document,
  and a back-index goes stale on the next entry that joins or leaves.
- Any ranking the verb invents. Among entries the graph leaves unordered, the record's own position
  is the order, because a machine that orders by kinship is choosing priority.
- Scheduling. The verb reports which entries are eligible; which one a session takes is the caller's
  judgment, and a recommendation would be priority under another name.
- A cached file any verb reads back. Nothing in the program consumes what `--write` produces, and no
  gate depends on it existing.
- A machine format on every verb. The flag lands where a verb has structure to lose, and a drawing
  has none.
- Inlining the story documents. The plan names paths; the session opens the one story it is about to
  work, so the context it carries stays proportional to the work rather than to the epic.
- Acceptance criteria, tasks, or estimates on the epic itself. Those belong to the members, and this
  end state changes nothing about which document owns them.

## Governed by

- `docs/decisions/ADR-0005-an-epic-is-a-field-and-a-document.md` — one-way membership, derived
  completion, and the rule that an epic is not a sequencing fact, which bounds what this verb may
  report.
- `docs/explanation/plan-record.md` — eligibility, the two ranking rules, why nothing derived is
  stored, and the arithmetic distinction between closed out and done.
- `docs/explanation/command-surface.md` — one entry point, source-on-dispatch, where a verb resolves
  its zone, and the unresolved machine-format item this end state answers.
- `docs/explanation/stories-and-estimation.md` — which outcomes deliver, so the points a plan reports
  count `done` only and `reshaped` through its successor.
- `docs/guides/running-an-epic.md` — the judgment an epic is opened under, and the search this end
  state turns into a verb.
- `docs/plan/charter.md` — the no-go against a second store of anything the record already holds,
  which is the boundary the cached file has to argue itself inside.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — the clean-clone test that decides
  what a derived artifact outside the project may be relied on for.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list, the machine-format policy, and the
  boundary between the two epic verbs.
- `docs/explanation/plan-record.md` — the cost of one-way membership is paid by a verb rather than by
  a reader's grep.
- `docs/guides/running-an-epic.md` — the search becomes the verb, and the guide gains the handoff to
  a working session.
- `docs/reference/diagnostics.md` — the modes table, and which invocations write nothing.
- `man/plan.1.scd` — the synopsis and the command entries.
- `share/init/AGENTS.md` — an adopting project's method document teaches the handoff.

## Done when

`plan epic <id>` answers from this project's own record and from the worked example by naming its
directory; the answer includes every prerequisite a member depends on, marked by whether it serves
the epic; `--json` validates against a schema this project ships and gates; `--write` produces a file
that no verb reads, no check requires, and no commit contains; a bare `plan epic` names the epics
that exist and `--help` says which verb answers the other question; and an agent following the method
document alone can be pointed at one epic and reach the story it should start.

## Revisions

None.

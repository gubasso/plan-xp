# Diagnostics

Every mode the validating and writing commands have, every exit code they return, and the three
classes of thing they can say. Why the classes are split this way is
[Validation](../explanation/validation.md).

## Modes

```bash
plan validate [<plan-dir>]     # the checks and the schema half; writes nothing
plan next [<plan-dir>]         # what to start, in one line; writes nothing
plan epics [<plan-dir>]        # every end state and what remains; writes nothing
plan epics --json              # the same rollup, as a parseable object
plan epic <id> [<plan-dir>]    # one end state as an execution plan; writes nothing
plan epic <id> --json          # the same answer, against the shipped schema
plan epic <id> --write         # that payload to the user cache; prints the path
plan fix --slots [<plan-dir>]  # legal candidates per position; writes nothing
plan fix [<plan-dir>]          # the one mode that writes
plan move <id> --to <lane>     # perform a transition; writes three files
```

`plan validate` and `plan fix` run one implementation of the checks, so the gate a hook calls and the
gate a person calls cannot disagree. `validate` adds the schema checks when `check-jsonschema` is on
PATH, and reports which of the two happened:

```console
$ plan validate
ok: 6 stories, 1 epic, 1 open question
schemas: skipped — check-jsonschema not on PATH
```

A skipped check is always named. A green report covering a check nobody ran is worse than a red one.
With no linter beside the command there is nothing left to validate at all, and that is a
failure rather than a skip.

| Condition                                                     | Exit |
| ------------------------------------------------------------- | ---- |
| the record satisfies the linter, and the schemas when present | `0`  |
| either half rejects the record                                | `1`  |
| no linter beside the command                                  | `1`  |
| the walk finds no `.plan-xp.yml`                              | `2`  |
| more than one plan directory is named                         | `2`  |

The plan directory is optional on every verb. Neither it nor anything else has a
default, for the reason in [Config](./config.md); what a verb has instead is the walk described in
[Command surface](../explanation/command-surface.md).

`plan epics` reports every end state at zero rather than omitting one nothing has joined, and exits 0
on an empty `epics/` with no output at all. It judges no epic as stale: completion is derived, and
whether a finished end state should be retired is a review question with no threshold a tool can
pick.

`plan epic` exits 2 on an id no document under `epics/` carries, naming the directory it searched: an
unknown id is a bad invocation rather than a record that failed a check. A bare invocation lists the
ids and exits 0.

`plan epic --write` is the one thing this program writes outside a project, and what it writes is
never read back. A missing, stale, or corrupt cache changes no verb's answer and fails no check.

The journal's checks are in [Transition journal](./transition-journal.md), which names the class each
belongs to. One is a warning rather than a failure: an out-of-order pair, which a person repairs by
reading two adjacent lines and which breaks nothing downstream meanwhile. The disagreement between an
entry's lane and its last event is a failure, and an entry with no journal is held to none of it.

`plan move` is the third verb that writes, and the only one that writes to a record a person
maintains. Its preflight runs entire before any byte: a refused move leaves every file byte-identical,
which is what makes a half-move impossible rather than merely unlikely.

`plan init` is the other verb that writes, and it writes only paths it creates.

| Condition                                                           | Exit |
| ------------------------------------------------------------------- | ---- |
| the zone is complete after the run                                  | `0`  |
| a second run over a complete zone, having written nothing           | `0`  |
| an existing `.plan-xp.yml` declares a different `plan_dir`          | `1`  |
| a destination is occupied by a file where a directory belongs       | `1`  |
| a discovered markdownlint config sets MD043, under `--markdownlint` | `1`  |
| the emitted zone does not pass the self-check                       | `1`  |
| the scaffold payload is missing from the data directory             | `1`  |
| no `--plan-dir` and stdin is not a terminal                         | `2`  |
| a `--plan-dir` that is absolute or carries `.` or `..`              | `2`  |
| an unknown flag                                                     | `2`  |

Its self-check runs the checks shipped beside it. When they are absent the check is
reported as skipped, naming the degradation, rather than passing silently. `init` never walks: its
root is `--root` or the working directory, so it cannot scaffold into a parent project by surprise.

## Exit codes

| Code | Meaning                         |
| ---- | ------------------------------- |
| `0`  | the command did what was asked  |
| `1`  | a check did not hold            |
| `2`  | the invocation itself was wrong |

A warning never reaches an exit code.

`plan` uses the same three codes, so a caller can branch on the difference between a failed check
and a bad invocation without parsing output.

## The three classes

A failure names something the record cannot express correctly and no tool can decide: a dangling id,
a missing story file, a story in `doing` whose dependency is open. It exits non-zero.

A ranking failure names an order that contradicts the dependency graph. It also exits non-zero,
because a record whose top contradicts its own edges misleads whoever reads it first.

A warning names something the writer can repair on request. Today there is one: a close date out of
sequence in `closed.yml`. A warning reaches the reader and never reaches an exit code, because gating
on a fact the tool can fix buys friction and no falsifiability.

## What the default mode checks

Cross-file facts only. One lane file's own shape is the schema's job, and neither reimplements the
other's rules.

- Every id is unique across every lane, and across stories and epics alike.
- Every entry has one story file whose name matches, and every story file has one entry.
- Every epic file is named `<id>-<slug>.md`, no two claim one id, and no epic id is also a story id.
- Every `epic` field names a document that exists.
- Every id in `needs` exists, no entry needs itself, and the graph is acyclic.
- Nothing in `doing` or `review` has an open dependency or a blocking question.
- A closed entry has an outcome and a close date; a non-closed entry has neither.
- A `reshaped` entry names a `succeeded_by` that exists.
- Every `Blocks:` line names at least one existing id, none already in a work lane, and at least one
  still open.
- Every question section has a `Blocks:` line.
- A `.plan-xp.yml` exists at or above the zone, declares all three keys, and its `plan_dir` names the
  directory given.
- Every `Amends` path is relative and, unless its assertion opens with `new:`, resolves against the
  project root, in stories and epics alike.
- A `story` or a `spike` has a fenced block under `Example`.
- R1 and R2 hold: in `todo.yml` no ineligible entry sits above an eligible one, and in `backlog.yml`
  and `todo.yml` no entry sits above an entry it needs.
- `lane:` in each file matches the filename.

It does not check `Governed by` paths. Adding that check is a new gate, not a path fix, and it has
not been decided.

## The writer's guarantees

`--rank-fix` moves original line blocks. It never re-serialises YAML and never moves an entry
between lanes.

- Deterministic: the same input produces the same output.
- Identity-preserving on legal input: a legal record comes out byte-identical, final newline
  included or omitted as it was found.
- Idempotent: a second run has nothing left to do.
- Non-canonical: a different legal permutation is also a fixed point, so a legal order a person or an
  agent chose is never disturbed.

It refuses to write at all when any content check fails, or when the graph is cyclic. Never invoke it
from a hook: validation must remain falsifiable, so a close ceremony runs the repair explicitly and
then validates.

## Runtime

The checks need bash, coreutils, grep, sed, and awk. They shell out to nothing else — no `yq`, no
`jq`, no Python — which is why the canonical YAML subset is narrow.

An optional dependency may be declared by a view, under the rule in
[ADR-0012](../decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md): it must
improve output and never gate it, and it owes a devShell entry, a probe with a version floor, and a
declared fallback naming its degradation in one line. This document is the manifest those probes are
listed in.

| Tool               | Probed by       | Absent                                            |
| ------------------ | --------------- | ------------------------------------------------- |
| `check-jsonschema` | `plan validate` | `schemas: skipped — check-jsonschema not on PATH` |

The probe is presence alone. What is asked of the tool is that it validate against draft 2020-12,
which every release that reads the shipped schemas at all can do, so a floor would name a number
nothing depends on. `plan validate` degrades to the cross-file checks, which is the half that needs
no runtime beyond the base one.

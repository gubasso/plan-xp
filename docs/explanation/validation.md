# Validation

What proves a record is coherent, split across two artifacts that do not reimplement each other.
The exact modes, codes, and checks are [Diagnostics](../reference/diagnostics.md).

## The ownership split

A JSON Schema owns one file's shape. The linter owns every fact that spans two.

[`plan-lane.schema.json`](../../share/schema/plan-lane.schema.json) validates field names, types,
ids, slugs, the three-point enum, and the closed-lane conditionals. It can do this because every
fact it checks is local: an entry either has an `outcome` or it does not, and whether that is legal
depends only on which file it is in.

[`plan-config.schema.json`](../../share/schema/plan-config.schema.json) does the same for
`.plan-xp.yml`, whose presence and required fields the linter owns and whose types it does not.

The cross-file checks at [`libexec/plan-lint`](../../libexec/plan-lint) validate what no single file can answer: whether an id is
unique across five files, whether a story file exists for an entry, whether a dependency graph has a
cycle, whether an order is legal.

Three more face the other way. They describe what a verb emits rather than what a project writes:
nothing validates a record against them, and a consumer validates a payload against them.

| Schema                                                                        | Emitted by              |
| ----------------------------------------------------------------------------- | ----------------------- |
| [`plan-epic.schema.json`](../../share/schema/plan-epic.schema.json)           | `plan epic <id> --json` |
| [`plan-epics.schema.json`](../../share/schema/plan-epics.schema.json)         | `plan epics --json`     |
| [`plan-epic-list.schema.json`](../../share/schema/plan-epic-list.schema.json) | `plan epic --json`      |

One per shape, including the two-field listing, because
[ADR-0027](../decisions/ADR-0027-a-machine-format-is-a-flag-on-the-verbs-that-have-structure.md)
obliges a verb offering a format to ship a schema for it, and a payload small enough to skip is a
payload a consumer still has to guess at.

The rollup and the single-epic plan take their arithmetic from one implementation rather than sharing
a schema — they answer different questions — and a case asserts the two report identical numbers for
one epic.

The linter reads a second file kind too. A transition journal has no schema — validating one would
need a JSON parser to read what the schema described, and that is the dependency the narrow subset
exists to avoid — so every check on it is the linter's, including the one that spans the two halves:
an entry's last event must name the lane it sits in. That check is what makes the lane files and the
journal one record rather than two stores. See
[Transition journal](./transition-journal.md).

The split is not an implementation detail. It is what lets a project wire schema validation into an
editor and get instant feedback on the file being typed, while the expensive whole-record check runs
once at commit time.

## Why the YAML subset is narrow

Both artifacts accept flat mappings, one entry nesting level, and flow sequences for lists. Anchors,
aliases, block scalars, and multi-document YAML are rejected.

This keeps the linter dependency-free: bash, coreutils, grep, sed, awk, and nothing else. No `yq`,
no `jq`, no Python runtime. A project can drop the linter into a hook on any Unix host and have it
work, which is the property that makes the method adoptable before a project has a toolchain.

It also keeps the record human-scannable. A plan a person cannot read without a YAML processor is a
plan that only exists inside a tool, and the whole design premise is that the record is plain files
first.

The cost is a real restriction on what a record may express, and it is paid knowingly.

## Three classes, and why there are three

A failure names something the record cannot express correctly and no tool can decide: a dangling id,
a missing story file, a story in `doing` whose dependency is open.

A ranking failure names an order that contradicts the dependency graph. It is a separate class in the
implementation and the same class to a caller — it also exits non-zero — because a record whose top
contradicts its own edges misleads whoever reads it first, and the first entry of `todo.yml` is the
one fact the whole ranking design exists to make trustworthy.

A warning names something the writer can repair on request. Gating on a fact the tool can fix buys
friction and no falsifiability: the person who hits the gate runs the repair and commits, having
learned nothing and proved nothing. So the log order warns, and the repair restores it.

## The writer, and why it is allowed to write at all

A linter that edits the thing it lints is a strange object, and the four guarantees are what make it
safe rather than convenient.

Deterministic, so two runs on one input agree. Identity-preserving on legal input, so a legal record
comes out byte-for-byte unchanged — including the presence or absence of a final newline, which is
the detail that catches a writer that re-serialises. Idempotent, so a second run has nothing left to
do. Non-canonical, so a different legal permutation is also a fixed point and a legal order somebody
chose on purpose is never normalised away.

It moves original line blocks. It never re-serialises YAML, which is what preserves comments,
modelines, blank lines, and free-form notes. It never moves an entry between lanes, because lane
membership is a human decision and a tool that could promote work would be a tool that plans.

It refuses to write when any content check fails or the graph is cyclic, so a broken record is never
reordered into a differently broken record.

No hook invokes it. Validation must stay falsifiable, so a close ceremony runs the repair explicitly
and then validates read-only.

## Unresolved

- `Governed by` paths are not validated, while `Amends` paths are. The asymmetry is a scope
  decision, not a principled one.
- The linter parses the record twice in the repair mode: once to validate, then again by re-invoking
  itself after writing. That is the simplest correct thing and it is visibly wasteful.
- Nothing checks that a lane file's entries are the ones the story documents expect in the reverse
  direction beyond filename agreement, so a story whose content contradicts its entry passes.

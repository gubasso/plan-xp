# 011 — `plan graph`

## Goal

A reader sees which edges constrain the work, and what closing one story would make eligible.

## Example

The ladder puts one row per node and one column per edge in flight, so the names stay beside the
nodes.

```console
$ plan graph
│ │ ●           006  the-lane-entry-carries-a-summary
┌─┼─┤
● │ │           003  share-the-record-parser
│ │ ├─┐
│ │ │ ●         005  the-project-config-file

$ plan graph --unblocks 003
closing 003 makes eligible: 004
```

Today the edges exist only as `needs` lists and `Blocks:` lines nobody can see together.

## Core

A ladder, not a layered drawing: one row per node in topological order, one column per edge currently
in flight, and no dependency outside the base runtime.

## In scope

- Dependency edges from `needs`, and question edges from `Blocks:`, drawn as distinct glyphs.
- A column opens when a node is drawn and closes on its last child, so a column is reused the moment
  it frees and the width is the number of edges in flight rather than the number of nodes.
- `--unblocks <id>`, answering what closing one entry would make eligible.
- The topological order and the eligibility predicate taken from the record library, so this drawing
  and every other view of the same edges cannot disagree about them.
- The prototype at `stories/011-plan-graph/graph-ladder` is rewritten into the program, not copied.

## Out of scope

- Edge routing or crossing minimisation. The ladder says which edges exist, not what shape they have.
- Nesting. A ladder cannot nest, and the one tool measured that can costs roughly thirty times the
  whole adopted set.
- A second layout behind a flag. One drawing, or the tests double.

## Governed by

- `docs/explanation/terminal-rendering.md` — the ladder, the measurement behind choosing it over a
  ranked layout, and the Box Drawing tier it uses.
- `docs/explanation/plan-record.md` — what an edge is: `needs` sequences and a question blocks, and
  an epic does neither.
- `docs/decisions/ADR-0013-colour-carries-data-only-in-a-continuous-panel.md` — the graph is read row
  by row, so the glyphs carry the structure.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/explanation/terminal-rendering.md` — the prototype paragraph becomes a pointer to the
  implementation.
- `man/plan.1.scd` — one verb leaves the unimplemented list.

## Acceptance

- A known graph produces a known ladder — `plan_graph::ladder_golden`.
- A column is reused after its last child — `plan_graph::column_reuse`.
- A question edge is drawn distinctly from a dependency edge — `plan_graph::edge_kinds`.
- `--unblocks` names exactly the entries that become eligible — `plan_graph::unblocks`.
- Stripping the escapes leaves the structure readable — `plan_graph::survives_a_pipe`.
- A record with no edges renders one node per row and exits 0 — `plan_graph::no_edges`.

## Tasks

- [ ] Rewrite the prototype into the program.
- [ ] Add the question-edge glyph and `--unblocks`.
- [ ] Write the golden file and the column-reuse case.

## Rabbit holes

- Reaching for a layout tool because the ladder crosses — escape: it says which edges exist, and
  that was the measured trade.
- Drawing epic membership as an edge — escape: an epic is not a sequencing fact.

## Done when

The graph renders from the record alone, the prototype is deleted with the story that replaced it,
and `--unblocks` answers without a second parse.

## Revisions

None.

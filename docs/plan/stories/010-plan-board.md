# 010 — `plan board`

## Goal

The five lanes render as a board, with the current story marked and blocked entries shown rather
than hidden.

## Example

```console
$ plan board docs/plan
todo (2)                      doing (0)          review (0)
  ▸ 003 share-the-record…       —                  —
    004 plan-next-and-va… ⛒Q
```

Today reading the board means opening five files and cross-referencing ids by eye.

## Core

The board is derived on every run and never committed, so it cannot disagree with the record it came
from.

## In scope

- Five lanes, in workflow order, with a count each.
- The current story marked: the topmost entry of `doing.yml`, else the topmost of `todo.yml`.
- Blocked entries shown with a badge, not hidden — dependency-blocked and question-blocked are
  distinct badges, because they are cleared by different acts.
- Column joining through the toolkit from 007, so variable-height lanes align without an off-by-one.
- The narrow layout below the breakpoint, where lanes stack and `todo` leads.

## Out of scope

- Writing the board anywhere. It is rendered on demand.
- Any interaction. A lane move is a judgment this record reserves to a person.
- Grouping by epic. That is 009's rollup, and a board that grouped would be asserting a priority.

## Governed by

- `docs/explanation/plan-record.md` — what the current story is, and why blocked is a derived badge
  rather than a lane.
- `docs/decisions/ADR-0011-the-dashboard-renders-to-a-terminal.md` — one target, two layouts, one
  breakpoint, and why no TUI.
- `docs/decisions/ADR-0013-colour-carries-data-only-in-a-continuous-panel.md` — a board is read row
  by row, so every badge is a glyph and colour only reinforces it.
- `docs/explanation/terminal-rendering.md` — the joiner and its fallback.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/reference/diagnostics.md` — the verb and its behaviour on an empty record.
- `man/plan.1.scd` — one verb leaves the unimplemented list.

## Acceptance

- The current story is the topmost `doing` entry when that lane is occupied —
  `plan_board::current_prefers_doing`.
- A dependency-blocked and a question-blocked entry carry distinct badges —
  `plan_board::badges_are_distinct`.
- Stripping the escapes leaves every badge and every id readable — `plan_board::survives_a_pipe`.
- A record with five empty lanes renders and exits 0 — `plan_board::empty_is_zero`.
- Below the breakpoint the lanes stack with `todo` first — `plan_board::narrow_layout`.

## Tasks

- [ ] Implement the lane read and the badge derivation.
- [ ] Draw through the toolkit and the joiner.
- [ ] Write the layout and pipe-safety cases.

## Rabbit holes

- Hiding blocked entries to make the board look clean — escape: a blocked entry is the information.
- Storing the rendered board — escape: derived on every run is what keeps it honest.

## Done when

The board renders from the record alone, marks one current story, and stays readable when piped.

## Revisions

- Inherited from draft id 010.

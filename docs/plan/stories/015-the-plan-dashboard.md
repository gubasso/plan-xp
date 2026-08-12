# 015 — The Plan Dashboard

## Goal

Four panels compose onto one screen, so the state of the work is one command rather than four.

## Example

```console
$ plan dashboard docs/plan
now                                    delivery
todo (2)  doing (0)  review (0)        2026-07-06  ████▌   4 pts
  ▸ 003 …    —          —              2026-07-20  █████▊  5 pts

scope                                  map
001 the-plan-record  ███████▎  12/30   │ │ ●  006 the-lane-entry…
002 the-dashboard    ········   0/4    ┌─┼─┤
```

Today each panel is its own command and nothing puts them side by side.

## Core

The dashboard owns layout and nothing else. It calls the verbs that own its panels, so the dashboard
and a verb can never disagree about a number.

## In scope

- Four panels grouped by the question each answers: what is true now, what was delivered, how much is
  left, and how the work is wired.
- Two widths, one breakpoint at 100 columns, read from `stty size`.
- Every panel derived on each render and written nowhere.
- A panel whose verb reports unknown renders its reason rather than being omitted.

## Out of scope

- Computing anything. A number the dashboard calculated would be a second implementation.
- Any output target other than the terminal. A second target requires its own decision record.
- Interaction. The dashboard is a read.

## Governed by

- `docs/decisions/ADR-0011-the-dashboard-renders-to-a-terminal.md` — the single target, the two
  layouts, the breakpoint, and why no TUI and no writer matrix.
- `docs/decisions/ADR-0013-colour-carries-data-only-in-a-continuous-panel.md` — which of the four
  panels may spend meaning on colour, and which must survive a pipe.
- `docs/explanation/terminal-rendering.md` — the joiner, and why a hand-rolled column join is the bug
  every board has.
- `docs/explanation/command-surface.md` — a verb calls a verb, so a number has one implementation.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list, and the composition rule.
- `docs/reference/diagnostics.md` — the verb, and its behaviour when a panel is unknown.
- `man/plan.1.scd` — one verb leaves the unimplemented list.

## Acceptance

- Every number matches the verb that owns it — `plan_dashboard::agrees_with_verbs`.
- Below the breakpoint the panels stack — `plan_dashboard::narrow_layout`.
- A panel reporting unknown renders its reason — `plan_dashboard::unknown_is_shown`.
- Nothing is written to disk — `plan_dashboard::writes_nothing`.
- An empty record renders four panels and exits 0 — `plan_dashboard::empty_is_zero`.

## Tasks

- [ ] Compose the four panels through the joiner.
- [ ] Implement the breakpoint and the stacked layout.
- [ ] Write the agreement case against each owning verb.

## Rabbit holes

- Computing a number inline because the call was awkward — escape: composition is the whole point.
- Adding a fifth panel — escape: four questions, and a fifth needs its own reason.

## Done when

One command answers the four questions, every number traces to the verb that owns it, and nothing is
written.

## Revisions

- Inherited from draft id 014. The four-page grouping it composes came from the draft's own pages
  specification, which is now this story's epic.

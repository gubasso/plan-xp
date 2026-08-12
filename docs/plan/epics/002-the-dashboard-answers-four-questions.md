# 002 — The Dashboard Answers Four Questions on One Screen

## Goal

One screen answers what is true now, what was delivered, how much is left, and how the work is wired
— four questions grouped by what a reader is asking, not by which verb happens to produce them.

## Example

Today each panel is a separate command, and there is nowhere the four sit together.

```console
$ plan dashboard docs/plan
now                                    delivery
todo (2)  doing (0)  review (0)        2026-07-06  ████▌   4 pts
  ▸ 003 …    —          —              2026-07-20  █████▊  5 pts

scope                                  map
001 the-plan-record  ███████▎  12/30   │ │ ●  006 the-lane-entry…
002 the-dashboard    ········   0/4    ┌─┼─┤
```

## Core

An indicator belongs to the page whose question it answers, and nowhere else. A number appears once,
computed by the verb that owns it.

## Out of scope

- Grouping the panels by the program's shape rather than by the reader's question. That grouping was
  tried first and is what this end state replaces.
- A fifth page. Four questions, and a fifth needs its own reason.
- Any panel that computes. Composition is the whole design.
- A rendering target other than the terminal.
- Degrading all four pages when history is unavailable. The split on git is the one that pays: a
  shallow clone loses exactly one page rather than weakening every one.

## Governed by

- `docs/decisions/ADR-0011-the-dashboard-renders-to-a-terminal.md` — the single target, the two
  layouts, the breakpoint, and why no TUI and no writer matrix.
- `docs/decisions/ADR-0013-colour-carries-data-only-in-a-continuous-panel.md` — which page may spend
  its meaning on colour, and which must survive a pipe.
- `docs/explanation/terminal-rendering.md` — the joiner, the glyph tiers, and the padding constraint
  every panel is laid out under.
- `docs/explanation/plan-record.md` — what each indicator is derived from, and why none is stored.

## Amends

- `docs/explanation/command-surface.md` — the composition rule, and the dashboard's place in the verb
  list.

## Done when

The four pages render from the record alone, every indicator traces to the verb that owns it, a
shallow clone degrades exactly one page with its reason, and every page is legible with the optional
tools absent and the escapes stripped.

## Revisions

- Created from the draft's own pages specification, which listed the four pages, their indicators,
  seven indicators with no owner, and five unresolved items. The seven ownerless indicators are
  recorded against the story that would extend to carry each; the five unresolved items are the
  bars above and the notes here rather than open questions, because none blocks a story that exists
  today: truncation has no rule, delegation versus width is undecided, work-in-progress limits have
  no owner, colour suppression through a delegated call is unspecified, and exit codes stop at the
  empty record.

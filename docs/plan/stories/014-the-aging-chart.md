# 014 — The Aging Chart

## Goal

Work in flight is visible as bars against a threshold, so a story that has been open too long is seen
rather than remembered.

## Example

```console
$ plan aging
004  plan-next-and-validate   ████████████▍         12d
006  the-lane-entry…          ████████████████████▏ 31d  ⚠
                              └──────────────┴ threshold 21d
```

Today the age exists as a number in `plan flow` and nothing draws it.

## Core

The chart renders the age 013 already measures and computes nothing new. Without a threshold the bars
stay and the mark goes.

## In scope

- One bar per entry in `doing` and `review`, scaled to the longest.
- A threshold read from the config, drawn as a rule, with a glyph on every row past it.
- The glyph, not the colour, is the alarm — so it survives a pipe.
- Without a configured threshold the chart still renders, without marks.

## Out of scope

- Measuring age. That is 013, and computing it twice would let the two disagree.
- Gating on the threshold. A slow story is information.
- A default threshold. A number a tool picked is a number nobody agreed to.

## Governed by

- `docs/decisions/ADR-0013-colour-carries-data-only-in-a-continuous-panel.md` — this panel is read row
  by row, so the alarm is a glyph and colour only reinforces it.
- `docs/explanation/terminal-rendering.md` — eighth-cell precision, and why a rounded bar is a lie.
- `docs/reference/config.md` — every key is required and none has a default, which is why an absent
  threshold removes the mark rather than inventing one.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the journal 013 folds, which
  is why an age this chart draws is the same in a shallow clone as in a full one.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/reference/config.md` — the threshold key, if this story adds one.
- `man/plan.1.scd` — one verb leaves the unimplemented list.

## Acceptance

- Every row past the threshold carries a glyph — `plan_aging::threshold_glyph`.
- Stripping the escapes leaves the marks readable — `plan_aging::survives_a_pipe`.
- Without a threshold the bars render and no row is marked — `plan_aging::no_threshold`.
- The ages match `plan flow` exactly — `plan_aging::agrees_with_flow`.
- Empty work lanes render nothing and exit 0 — `plan_aging::empty_is_zero`.

## Tasks

- [ ] Read ages from the 013 code path rather than recomputing.
- [ ] Draw through the toolkit from 007.
- [ ] Write the threshold and pipe-safety cases.

## Rabbit holes

- Colouring the alarm and nothing else — escape: strip the escapes and the alarm is gone.
- Recomputing age locally because the call was awkward — escape: two implementations disagree.

## Done when

The chart draws the ages 013 measures, marks with a glyph, and stays readable when piped.

## Revisions

None.

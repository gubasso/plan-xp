# 007 — The Render Toolkit

## Goal

Every panel draws through one set of renderers, so a bar means the same thing in four places and a
width bug is fixed once.

## Example

Each renderer takes numbers on stdin and writes glyphs on stdout, so each is testable alone.

```console
$ printf '4 5 2 7 3 6 1 5 8 4 4 6\n' | plan-render sparkline
▄▅▂▇▃▆▁▅█▄▄▆

$ printf '001 the-plan-record\t7\t11\n' | plan-render hbar --width 24
  001 the-plan-record   ███████████████▎········   7/11
```

Today nothing renders, and the first verb to need a bar would define what a bar is for everything
after it.

## Core

Four renderers over one convention: a label, a value, and a width in, glyphs out. None knows what a
lane is.

## In scope

- `sparkline` — a series to eighth-blocks, min-to-max scaled. A degenerate range renders mid-height,
  because a flat series has no shape and rendering it empty or full would assert one.
- `hbar` — a horizontal bar at eighth-cell resolution, which is what keeps three elevenths from
  rounding into a lie.
- `vbar` — a column chart, stacking text rows for range beyond eight levels.
- `halfblock` — two data rows per text row, for the continuous panels ADR-0013 permits to be
  colour-only.
- The column joiner: `gum join` when present, stacked sections otherwise, chosen once here rather
  than in each panel.
- A `--plain` tier replacing Block Elements with ASCII, with colour applied by the caller.
- ADR-0011 and ADR-0013 move from `Proposed` to `Accepted`, because this is the first story that
  renders anything and both decide what a renderer may do.

## Out of scope

- Any renderer no panel needs yet. Each lands with its first caller.
- Reading the record. A renderer takes numbers, which is what makes it testable.
- A width table for wide characters. Labels stay ASCII and the locale is asserted.

## Governed by

- `docs/explanation/terminal-rendering.md` — the padding trap, the glyph tiers, eighth-cell
  precision, and the half-block rule, with the measurements behind each.
- `docs/decisions/ADR-0013-colour-carries-data-only-in-a-continuous-panel.md` — which renderer a
  panel may reach for, and why `halfblock` output is second-class.
- `docs/decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md` — `gum` is
  optional, so the joiner ships its fallback in the same change.
- `docs/decisions/ADR-0011-the-dashboard-renders-to-a-terminal.md` — one target, so these emit
  terminal text and nothing negotiates a format.

## Amends

- `docs/decisions/ADR-0011-the-dashboard-renders-to-a-terminal.md` — status becomes `Accepted`.
- `docs/decisions/ADR-0013-colour-carries-data-only-in-a-continuous-panel.md` — status becomes
  `Accepted`.
- `docs/explanation/terminal-rendering.md` — the renderers, their input convention, and which tier
  each emits.
- `docs/explanation/command-surface.md` — the internal module the panels draw through.

## Acceptance

- A known series produces a known sparkline — `render::sparkline_golden`.
- A flat series renders mid-height rather than empty — `render::sparkline_degenerate`.
- Three elevenths renders a partial cell rather than rounding — `render::hbar_eighths`.
- `--plain` emits no character outside ASCII — `render::plain_is_ascii`.
- The joiner produces identical content with and without `gum` — `render::join_fallback`.
- `halfblock` renders two data rows per text row — `render::halfblock_resolution`.

## Tasks

- [ ] Write the four renderers and the joiner.
- [ ] Add the `--plain` tier.
- [ ] Write the golden files and the fallback case.
- [ ] Move ADR-0011 and ADR-0013 to `Accepted`.

## Rabbit holes

- Padding a multibyte label with `printf "%-Ns"` — escape: awk pads by character count, which is
  right for Block Elements and wrong for any wide character; keep labels ASCII and assert the locale
  rather than building a width table.
- Letting a renderer read the record — escape: it takes numbers.

## Done when

Every panel in 009, 010, 012, and 015 draws through these, and no panel contains a glyph constant.

## Revisions

- Inherited from draft id 019.

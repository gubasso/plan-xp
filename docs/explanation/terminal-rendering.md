# Terminal rendering

The constraints every panel this project plans to draw has to satisfy, and the measured evidence
behind them. It exists so a renderer story starts from a decision rather than from a survey.

Everything a story here needs is below. A wider survey of the same ground — the full catalogue, the
rejected tools, the naming traps, and the rasterisation finding — is
[further reading](https://github.com/gubasso/exobrain-tech/blob/develop/programming/cli-design/13-terminal-output-toolbox.md),
never a prerequisite.

Measured on 2026-08-11 against nixpkgs unstable, by running each tool rather than by reading its
README. The figures are dated evidence, not a package index; the verdicts outlive them, and a story
that adopts one revalidates it when the story starts.

## Method, and why closure is measured as a set

Closure size is measured with `nix path-info -S` on a `buildEnv` of the candidate set, never on each
tool alone. Individual figures double-count shared dependencies badly: `gum` and `datamash` measure
51 MiB each, and together they measure 71 MiB, because most of each is glibc. A per-tool table would
have made the set look three times more expensive than it is.

Pipe safety has to be run, not read. The question is whether a tool emits ANSI when stdout is not a
terminal, and whether it honours [`NO_COLOR`](https://no-color.org/). A tool that colours
unconditionally cannot be redirected into a file, pasted into a fenced block, or diffed — and this
is neither visible from a version number nor usually documented.

```bash
count_escapes() { grep -c $'\033' || true; }
printf '...' | some-tool | count_escapes          # want 0
printf '...' | NO_COLOR=1 some-tool | count_escapes
```

## The padding trap

This is the single most load-bearing constraint, because it decides when a shell can lay out a panel
at all.

`awk`'s `printf "%-Ns"` pads by character count, not display width, and only in a UTF-8 locale.

```console
UTF-8:      |▇▇▇       |     ← correct: 3 chars, 3 columns
            |日本語       |     ← wrong:   3 chars, 6 columns
LC_ALL=C:   |▇▇▇ |          ← wrong:   pads by bytes
```

So shell-native padding is correct exactly when labels are ASCII and glyphs are Block Elements,
which is the common case here — and it requires asserting the locale rather than hoping for it.
Anything wider needs a real layout engine. `column -t` from util-linux is display-width aware and
effectively free.

## Glyph tiers

| Tier           | Range         | Portability                                                                                                                                                                          |
| -------------- | ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| ASCII          | —             | Universal. The fallback every renderer needs.                                                                                                                                        |
| Block Elements | U+2580–U+259F | Near-universal, and all of them are display-width 1. The default here, which is what makes shell-native padding viable.                                                              |
| Braille        | U+2800–U+28FF | Two by four dots per cell, so an 80 by 24 terminal is a 160 by 96 dot grid — the only route to a real scatterplot. Weakest font coverage, and screen readers announce it as braille. |

## Eighth-cell precision

[Block Elements](https://www.unicode.org/charts/PDF/U2580.pdf) carry left-anchored eighths
`▏▎▍▌▋▊▉` and a full `█`. Using them gives eight times the precision of a whole-cell bar, which is
the difference between rendering three elevenths honestly and rounding it into a lie.

```console
001 the-plan-record-answers-questions ███████████████▎········   7/11
002 the-dashboard-answers-four-questions ███▍··················   3/21
```

## The half-block rule

`▀` with a foreground colour for the upper half-cell and a background colour for the lower gives two
data rows per text row — a twelve-week stacked area chart in fourteen rows.

It works only with colour, and the consequence is severe enough to be its own rule: strip the escapes
and every row is an identical `▀`. All of the meaning was in the colour. Reserve the technique for a
panel read as a continuous field, never for a panel whose rows are read one at a time.

This is why colour carries data only in a continuous panel; the decision is
[ADR-0013](../decisions/ADR-0013-colour-carries-data-only-in-a-continuous-panel.md).

## A dependency graph is a ladder, not a layered drawing

A layered drawing is a hard layout problem and a tool's job. A ladder is not: one row per node in
topological order, one column per edge currently in flight, corners in
[Box Drawing](https://www.unicode.org/charts/PDF/U2500.pdf) characters. A column opens when a node is
drawn and closes on its last child, so a column is reused the moment it frees, and the width is the
number of edges in flight rather than the number of nodes.

```console
│ │ ●           006  the-lane-entry-carries-a-summary
┌─┼─┤
● │ │           003  share-the-record-parser
│ │ ├─┐
│ │ │ ●         005  the-config-file-is-required
```

Measured on the same twenty-node graph: 13 columns as a ladder, 77 as a ranked layout — and the
ladder had room for the names beside the nodes while the layered drawing had to move them to a
legend. It is the shape `git log --graph` uses, and it wins for the same reason: a row per node is a
line of text you can put a label on.

What it gives up is honest. It routes nothing, minimises no crossings, and cannot nest, so it says
which edges exist rather than showing their shape. About sixty lines of `awk`: rank each node,
allocate a lane per open edge, and pick each junction glyph from four bits of up, down, left, right.

A runnable prototype sits beside the story that will rewrite it, at
[`stories/011-plan-graph/graph-ladder`](../plan/stories/011-plan-graph/graph-ladder). It is evidence,
not a shipped program: it is not in `bin/`, not installed, and not on any PATH.

## The adopted set

| Tool                                                     | Version | Draws                                          | Pipe-safe |
| -------------------------------------------------------- | ------- | ---------------------------------------------- | --------- |
| [`gum`](https://github.com/charmbracelet/gum)            | 0.17.0  | Column joins of variable-height blocks, tables | yes       |
| [`datamash`](https://www.gnu.org/software/datamash/)     | 1.9     | Group-by sums and counts                       | yes       |
| [`asciigraph`](https://github.com/guptarohit/asciigraph) | 0.7.3   | Line and trend charts                          | yes       |

Combined as one environment: 71 MiB for all three.

`gum join --horizontal` is the specific reason to take a dependency for layout at all. Joining
variable-height blocks side by side without an off-by-one is the bug every hand-rolled board has.

`gum` is adopted, on the terms
[ADR-0012](../decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md) sets: the
column joiner reaches for it and stacks sections when it is absent, so no output depends on having
it. It is in the devShell because the case proving those two paths carry the same content has to run
both, and it is left out of the installed wrapper because a caller must be able to lack it.

`datamash` and `asciigraph` are not installed by this build. Each would owe the same three costs —
a devShell entry, a probe with a version floor, and a declared fallback — and the story that adopts
one is what pays them.

## The renderers

`lib/render.sh` holds four renderers and the joiner. Each takes numbers on stdin and writes glyphs on
stdout, knows nothing about a lane, and is therefore testable without a record.

| Renderer    | Takes                 | Emits                                              |
| ----------- | --------------------- | -------------------------------------------------- |
| `sparkline` | a series              | one row of eighth-blocks, min-to-max scaled        |
| `hbar`      | label, value, total   | a bar at eighth-cell precision                     |
| `vbar`      | label, value, per row | a column chart, stacking rows beyond eight levels  |
| `halfblock` | a grid of levels      | two data rows per text row, in colour              |
| `join`      | section files         | columns through `gum`, stacked sections without it |

Two behaviours are decisions rather than implementation. A flat series renders at mid-height, because
it has no shape and drawing it empty or full would assert a low or a high the numbers do not carry.
And `--plain` swaps Block Elements for ASCII across every renderer, so a terminal without the glyph
coverage loses the tier and not the panel.

## Declined, and why the number matters

`d2` 0.7.1 produced the best ASCII layout measured and is not adopted, at 2154 MiB — roughly thirty
times the whole adopted set. It is worth its closure for exactly one thing a shell cannot reach: a
graph whose nodes nest. Containers, subgraphs, a schema with tables inside databases. Nothing
planned here needs that, and the ladder beat its flat layout on the one graph both drew.

It is recorded rather than forgotten because the day a nested view is wanted, the measurement
already exists.

## Unresolved

- Truncation has no rule. Every panel will eventually meet a label longer than its column, and
  nothing here says whether to elide, wrap, or widen.
- The locale assertion the padding trap requires has no home yet. It belongs in a probe that runs at
  verb entry, and no verb entry exists.
- The figures age. Nothing revalidates them automatically, and the revalidation trigger is a story
  starting rather than a date passing.

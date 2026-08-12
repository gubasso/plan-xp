# 008 — `plan doctor` and the Dependency Manifest

## Goal

The program says what it needs and whether it has it, before a verb produces half a panel and dies.

## Example

```console
$ plan doctor
ok    bash 5.2            required
ok    awk (gawk 5.4.0)    required
ok    locale UTF-8        required — Block Elements misalign otherwise
warn  COLORTERM unset     required for colour ramps; panels degrade to plain
ok    datamash 1.9        optional — velocity group-by; fallback: an awk loop
miss  gum                 optional — board columns; fallback: stacked sections
      add pkgs.gum to your devShell
$ echo $?
1
```

Today a missing tool surfaces as a broken pipe halfway through a render.

## Core

One probe set, called from `doctor` and from every verb's entry. A probe reports; only `doctor`
aggregates and exits non-zero, because a view never gates on a fact it can degrade around.

## In scope

- Three probe classes: presence with a version floor; environment, meaning a UTF-8 locale and 24-bit
  colour; and behavioural, meaning a tool is fed a known input and its output checked.
- The behavioural class exists because a version number cannot express it: a tool that emits ANSI
  under `NO_COLOR` fails pipe safety, and a version bump could do that to any tool.
- Probing at verb entry, never mid-render.
- The manifest in `docs/reference/diagnostics.md`: the required set, the optional set, and for each
  optional entry its version floor, the panel it serves, and its fallback.
- Degradation announced in one line when a fallback is taken. Silent degradation reads as the good
  path.
- ADR-0012 moves from `Proposed` to `Accepted`.

## Out of scope

- Installing or vendoring a tool. The environment is the consumer's, and `doctor` reports.
- Gating a view on an optional tool. That is what makes it optional in fact rather than on paper.

## Governed by

- `docs/decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md` — the three
  obligations each optional dependency carries, and the two environment probes that gate regardless.
- `docs/explanation/terminal-rendering.md` — why a UTF-8 locale is a gate rather than a preference,
  and which tools were measured and adopted.
- `docs/reference/diagnostics.md` — the exit codes `doctor` must use, and the manifest it fills in.
- `docs/explanation/command-surface.md` — verb entry is where preflight runs.

## Amends

- `docs/decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md` — status becomes
  `Accepted`.
- `docs/reference/diagnostics.md` — the manifest, currently an empty list, and the degradation
  contract.
- `docs/explanation/command-surface.md` — preflight joins the dispatch description.
- `flake.nix` — every optional tool enters the devShell in the same change that probes for it.

## Acceptance

- A missing required tool exits non-zero and names it — `doctor::required_missing`.
- A missing optional tool warns, exits 0 on its own, and the verb still renders —
  `doctor::optional_missing_still_renders`.
- A tool below its version floor is reported as too old, not as present — `doctor::version_floor`.
- A non-UTF-8 locale is reported as a failure — `doctor::locale`.
- Taking a fallback prints one line saying so — `doctor::degradation_is_announced`.
- Every optional tool named in the manifest has a probe — `doctor::manifest_covered`.

## Tasks

- [ ] Write the probe set and the three classes.
- [ ] Wire preflight into every verb's entry.
- [ ] Write the manifest and add the tools to `flake.nix`.
- [ ] Write the cases, including a stubbed missing-tool fixture.
- [ ] Move ADR-0012 to `Accepted`.

## Rabbit holes

- Letting `doctor` install a tool — escape: it reports, and the devShell provides.
- Probing for a tool no panel uses — escape: a probe lands with its dependency.
- Caching probe results across a run — escape: verb entry runs once, so there is nothing to cache.

## Done when

Every optional dependency in the manifest has a probe, a version floor, and a fallback, and a run in
an environment missing all of them still renders every panel.

## Revisions

- Inherited from draft id 020. Its `Amends` on the tooling-root decision is gone: that decision was
  deleted before this record was created, and ADR-0012 now states its own base runtime inline.

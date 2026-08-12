# Host integration

The contract binding a plan zone to the project that owns it. This is the part a project adopting
plan-xp has to get right, and the part plan-xp works hardest not to over-specify.

The sequence for wiring it is [Wiring your project's documents](../guides/wiring-your-project-docs.md).
The exact keys are [Config](../reference/config.md).

## What is assumed, and what is not

plan-xp assumes your project has a documentation directory. That is the entire assumption.

It does not assume how that directory is organised. It has no opinion about whether you keep
decision records, whether your reference pages are grouped by capability, whether you follow
Diátaxis, or whether you have a `docs/` at all rather than a `documentation/` or a `_docs/`.

A story names the sources its work session must load and the documents that work must leave changed.
What kind of document each of those is — a decision record, a reference page, an RFC, a design note,
a plain file of prose — is your project's choice, made by the people and agents who know it. The
only thing checked is that the path resolves.

This is a deliberate narrowing. An earlier version of this method fixed those documents at
`docs/reference/<capability>.md`, organised by observable capability. Inside the one repository that
grew the method, that assumption was free. Shipped as a tool it becomes a hidden requirement to
adopt an entire documentation methodology in order to use a planning linter, which is a much larger
ask than the tool has any right to make.

## The project root, and how it is found

An `Amends` path is relative to the project root. So the linter has to know what the project root is,
and it is given exactly one directory: the zone.

The zone cannot be found from the config, because the config lives inside the zone. So the argument
locates the zone, and the config states the zone's own depth:

```yaml
docs_root: _docs
plan_zone: plan
```

Stripping `<docs_root>/<plan_zone>` from the tail of the given directory names the root exactly.

```text
given:      /srv/my-project/_docs/plan
declared:   _docs/plan
root:       /srv/my-project
```

This works at any depth and under any documentation-directory name. It replaces an earlier
mechanism that stripped exactly two path components, which is correct only for a zone exactly two
directories deep and silently wrong for every other one. Silently wrong is the operative word: the
old failure surfaced as an outbound reference that did not resolve, which reads as a broken
reference rather than as a misconfigured root.

When no config file is present the two-level guess is still taken, and announced as a warning naming
the degradation. That keeps a record written before the keys existed working, rather than breaking
it to enforce a setting.

## The two directions

`Governed by` is inbound. It names the individual sources the work session must load before it
starts — the constraint, the prior decision, the design page that makes this work make sense. It is
what a session reads instead of guessing.

`Amends` is outbound. It names the documents this work must leave changed, and it is a promise made
before implementation about where the durable statement of the new behaviour will end up.

Both name paths relative to the project root. Neither is confined to the docs root: a project whose
documentation lives in `_docs/` may perfectly well need to reference product knowledge elsewhere in
its tree, and `docs_root` locates the zone rather than fencing what may be referenced.

## A story is a diff, a durable document is a state

This is the doctrine the two fields exist to serve.

A story is future-facing and disposable as live guidance: it says what will be different and keeps
the agreement made for that change. A durable document is present tense: it says what the system
does now.

The `Acceptance` section specifies behaviour before implementation and names the tests that prove
it. In the same commit as the behaviour, those assertions are rewritten in the present tense into
the durable document. The story keeps its original acceptance as history; later stories may change
the live document without rewriting earlier stories.

Not every story creates or changes one. A chore never does, and internal work with unchanged
behaviour has nothing to state. Write `None` when that is the case — `None`, never an empty section,
because an empty section is indistinguishable from a section nobody filled in.

A spike produces an answer rather than behaviour. It exits through a decision record, a revision to
the story that prompted it, or a closed measurement.

Durable documents carry no inverse list of stories. Repository history already connects a line to
the commit and the story id that produced it, and a second index would drift.

## What is gated, and what is not

Gated, by the linter:

- Every `Amends` path is relative. An absolute path is rejected on its shape alone, because it
  resolves on one machine only.
- Every `Amends` path resolves against the computed project root, in stories and epics alike.
- The declared suffix actually ends the directory given, so a stale `docs_root` is caught rather
  than silently producing a wrong root.

Not gated, deliberately:

- Whether the named document is the right one. A path that resolves proves a file exists, not that
  it governs the work or that it is where the behaviour belongs.
- Whether the acceptance assertion actually reached the amended document. That is the one transfer
  the whole doctrine depends on, and no tool can see it.
- `Governed by` paths are not checked at all today. Checking them is a new gate rather than a path
  fix, and adding a gate is a decision that has not been taken.

Every one of those is a review responsibility, and they are listed as such in the
[review checklist](../reference/review-checklist.md) precisely because nothing else will catch them.

## Unresolved

- `Governed by` being unchecked is an asymmetry with `Amends` that has no principled defence, only a
  scope one. A project can misspell a source path and nothing notices.
- Nothing prevents a project from declaring a `docs_root` that does not exist. The suffix check
  proves the zone sits where the config says, not that the documentation directory is real.
- A reference into a sibling repository has no expression at all. Paths are project-relative by
  construction, so a monorepo splits cleanly and a two-repository arrangement does not.

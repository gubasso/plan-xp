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

The narrowing is deliberate. Fixing those documents at a path of this tool's choosing would make
adopting an entire documentation methodology a precondition for using a planning linter, which is a
much larger ask than the tool has any right to make.

## The project root, and how it is found

An `Amends` path is relative to the project root. So the linter has to know what the project root is,
and it is given exactly one directory: the zone.

The root is the directory holding `.plan-xp.yml`, found by walking up from the zone. Nothing is
derived and nothing is computed from the argument's shape:

```text
given:      /srv/my-project/_docs/plan
found:      /srv/my-project/.plan-xp.yml
root:       /srv/my-project
declares:   plan_dir: _docs/plan
```

This works at any depth and under any documentation-directory name. The alternative — assuming the
zone sits a fixed number of directories down — is correct for one common layout and silently wrong
for every other, and silently wrong is the operative word: it surfaces as an outbound reference that
does not resolve, which reads as a broken reference rather than as a misconfigured root.

The file is required. A walk that reaches the filesystem root without finding one has no project root
to offer, and says so rather than guessing. `plan_dir` is then held against the directory that was
given, so a zone that moved without the declaration following it is caught where it happened.

## What plan-xp writes, and what it never touches

`plan init` writes exactly two things: `.plan-xp.yml` at the project root, and the zone `plan_dir`
names. Both are paths it creates. It never writes to a file it did not create, in any mode.

Inside a zone it created, plan-xp owns one document: `AGENTS.md`, the statement of the method itself.
It lands there because the zone is the only directory plan-xp made, and therefore the only place it
may put a file of its own. It is self-sufficient by construction — no relative link, no dependency on
a plan-xp checkout, and the gate commands substituted from what the installed build carries — so an
agent working in the host has the rules and not only the record. Under create-only, a project that
writes its own is left alone.

What it teaches is bounded the same way as everything else here: how to plan with the record and how
to execute from it, and nothing about the host's code, tests, commits, or review process. The epic
loop is in that scope because both halves are operations on the zone — a planning session writes an
epic and the stories serving it, and an execution session names that epic, takes one eligible entry,
and asks again once it closes.

That rule is what bounds the one assumption above to a directory. A host's agent file and its
`.pre-commit-config.yaml` are read at most, and what belongs in them is printed for a person to
place. `--markdownlint` writes into `.markdownlint/` on request, under the same create-only rule, and
refuses when a config the host already discovers sets MD043 — a shape config that cannot win is a
gate that is not one.

There is no `--force` and no overwrite. A charter someone wrote is not recoverable through this
tool, so the escape is deleting the file and re-running, done deliberately.

## The two directions

`Governed by` is inbound. It names the individual sources the work session must load before it
starts — the constraint, the prior decision, the design page that makes this work make sense. It is
what a session reads instead of guessing.

`Amends` is outbound. It names the documents this work must leave changed, and it is a promise made
before implementation about where the durable statement of the new behaviour will end up.

Both name paths relative to the project root. Neither is confined to the documentation directory: a
project whose documentation lives in `_docs/` may perfectly well need to reference product knowledge
elsewhere in its tree, and `plan_dir` locates the zone rather than fencing what may be referenced.

A story frequently promises a document that does not exist. It is written into the backlog, sits
there while other work closes, and only then is implemented, so the page or the decision record it
must leave behind cannot be on disk when the entry is first committed. An assertion opening with
`new:` declares exactly that, and the path is exempt from the existence check for as long as the
entry lives — before the work, when the file is absent, and after it, when the file is there and a
closed story still names it. The path's shape is gated either way.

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
- Every `Amends` path resolves against the computed project root, in stories and epics alike, unless
  its assertion opens with `new:`.
- A config exists above the zone, and declares all three keys. Absence is a failure, not a warning:
  no tool can supply a plan directory or an iteration anchor on a project's behalf.
- The declared `plan_dir` names the directory given, so a stale declaration is caught rather than
  silently producing a wrong root.

Not gated, deliberately:

- Whether the named document is the right one. A path that resolves proves a file exists, not that
  it governs the work or that it is where the behaviour belongs.
- Whether the acceptance assertion actually reached the amended document. That is the one transfer
  the whole doctrine depends on, and no tool can see it.
- Whether a `new:` promise was kept, or whether the marker is honest. A path marked new is one the
  linter never opens, so a stale marker on a document that already exists costs nothing and a marker
  on a document nobody wrote costs the promise.
- `Governed by` paths are not checked at all today. Checking them is a new gate rather than a path
  fix, and adding a gate is a decision that has not been taken.

Every one of those is a review responsibility, and they are listed as such in the
[review checklist](../reference/review-checklist.md) precisely because nothing else will catch them.

## Unresolved

- `Governed by` being unchecked is an asymmetry with `Amends` that has no principled defence, only a
  scope one. A project can misspell a source path and nothing notices.
- The walk stops at the first `.plan-xp.yml` above the zone. A project nested inside another that
  also uses plan-xp resolves against whichever root is nearer, and nothing warns that a second one
  exists further up.
- A reference into a sibling repository has no expression at all. Paths are project-relative by
  construction, so a monorepo splits cleanly and a two-repository arrangement does not.

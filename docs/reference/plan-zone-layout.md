# Plan zone layout

The shape a project creates inside its own documentation directory. This is a specification a reader
instantiates, not an index of anything that exists here.

```text
<plan_dir>/
  README.md             how to read this record
  AGENTS.md             the method, self-sufficient in the host project
  charter.md            what the project is for, and what it will not do
  open-questions.md     questions that block named entries
  lanes/
    backlog.yml
    todo.yml
    doing.yml
    review.yml
    closed.yml
  stories/
    <id>-<slug>.md      the story; always
    <id>-<slug>/        non-narrative artifacts; only when needed
  epics/                only when a goal outgrows one story
    <id>-<slug>.md
```

All five lane files exist even when one is empty. A missing lane file is a failure, not an empty
lane: the record's shape is fixed so that a reader never has to ask whether a lane is absent or
merely unused.

`epics/` is created only when a goal outgrows one story. `stories/<id>-<slug>/` is created only when
a story produces a trace, a fixture, or a diagram source.

`plan init` creates everything above except those two, and the config it writes at the project root.
It creates no `epics/` and no first story: both are earned, and an invented one would have to be
deleted before it could be believed.

## Where the zone may sit

Anywhere inside the documentation directory, at any depth, under any name. `docs/plan` is the most
common answer; `_docs/plan` and `docs/work/plan` are equally valid. What makes any of them work is
that `.plan-xp.yml` at the project root declares `plan_dir`; see [Config](./config.md).

## What the project supplies

The schemas and the linter are not copied into the zone. They come from an installed plan-xp:

```text
$PREFIX/share/plan-xp/schema/plan-lane.schema.json
$PREFIX/share/plan-xp/schema/plan-config.schema.json
$PREFIX/share/plan-xp/init/
```

A copy in the zone would be a second source of truth that drifts from the version the gate actually
runs. A `yaml-language-server` modeline pointing at a copy is editor convenience; the hook is what
is authoritative.

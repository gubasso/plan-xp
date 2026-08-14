# Adopting plan-xp

Put a working, gated plan zone in your project. Finish this and `plan validate` passes on a record you
can start using.

The one prerequisite: your project has a documentation directory. Any name, any depth.

## 1. Install

```bash
nix profile install github:gubasso/plan-xp
# or, without Nix, from a checkout:
./install.sh
```

Confirm it landed, and note where the shipped data went — later steps read from there.

```console
$ plan version
0.1.0
$ plan help
plan — a plan zone you can validate, for a project whose docs you own.
```

The data directory is `$PREFIX/share/plan-xp/`, holding `schema/`, `init/`, and `example/`. With a
Nix profile install that is `~/.nix-profile/share/plan-xp/`; with `./install.sh` as a normal user it
is `~/.local/share/plan-xp/`.

## 2. Decide where the zone sits

One value, and there is no default because plan-xp does not assume a layout: `plan_dir`, from your
project root to the zone. Often `docs/plan`, sometimes `_docs/plan`, sometimes something else.

## 3. Scaffold it

```bash
cd my-great-project
plan init --plan-dir docs/plan
```

Run without `--plan-dir` it asks, naming `docs/plan` as an example and offering no pre-filled answer.
Run without `--plan-dir` and without a terminal it exits 2, because the value has to come from
somewhere and there is nowhere left to get it.

```console
$ plan init --plan-dir docs/plan --iteration-start 2026-08-17
wrote   .plan-xp.yml
wrote   docs/plan/
wrote   docs/plan/lanes/
wrote   docs/plan/README.md
wrote   docs/plan/charter.md
wrote   docs/plan/open-questions.md
wrote   docs/plan/AGENTS.md
wrote   docs/plan/lanes/backlog.yml
wrote   docs/plan/lanes/closed.yml
wrote   docs/plan/lanes/doing.yml
wrote   docs/plan/lanes/review.yml
wrote   docs/plan/lanes/todo.yml
wrote   docs/plan/stories/
schemas: /home/you/.local/share/plan-xp/schema
templates: /home/you/.local/share/plan-xp/init/templates
self-check: ok
```

All five lane files exist even though every one of them is empty. A missing lane file is a failure,
not an empty lane.

`epics/` is not created, and neither is a first story. Both are earned.

The command is create-only. A path that exists is reported and left alone, every destination is
checked before the first byte, and a second run over a complete zone writes nothing and exits 0. It
never writes to a file it did not create, so the two files that belong to your project — your agent
file and your `.pre-commit-config.yaml` — are read at most, and what belongs in them is printed.

There is no `--force`. Overwriting a charter someone wrote is not recoverable through this tool; the
escape is deleting the file and running again, done deliberately. Use `--dry-run` first if you want
to see the list before anything lands.

## 4. Fill in the charter

`init` wrote a real `.plan-xp.yml` and a placeholder charter. Edit `docs/plan/charter.md`: what the
project is for, the pillars every story is judged against, the no-gos. The placeholders are
angle-bracketed, so anything you leave unedited is obvious.

## 5. Write the first story

```bash
cp "$(dirname "$(dirname "$(command -v plan)")")/share/plan-xp/init/templates/story.md" \
    docs/plan/stories/001-your-slug.md
```

Keep every heading — the shape is fixed and step 7 gates it. A `story` or a `spike` needs a fenced
block under `Example`.

Then add its entry to a lane. A story you intend to start goes in `todo.yml`:

```yaml
lane: todo
stories:
  - id: "001"
    slug: your-slug
    type: story
    points: 2
    summary: "One capped paragraph saying what this entry is, so the lane file answers without a file read."
    needs: []
```

The id and the slug must match the filename in both directions.

`Governed by` and `Amends` reference documents your project already owns. Which documents, and in
what shape, is [Wiring your project's documents](./wiring-your-project-docs.md).

The method the zone teaches is `docs/plan/AGENTS.md`, which `init` wrote. It is self-sufficient: an
agent working in your project needs nothing else to write a story, move a lane entry, or run the gate.

## 6. Gate it

```console
$ plan validate
ok: 1 story, 0 epics, 0 open questions
schemas: ok
```

No path: the zone is found by walking up from wherever you are to `.plan-xp.yml`, so this is the
call from anywhere in your project. Name a directory to reach another project's zone. The
`schemas:` line says whether the schema half ran — `skipped` means `check-jsonschema` is not on
PATH, and the cross-file checks ran without it.

Ask what to start next, which is the call an agent makes first:

```console
$ plan next
001  Your Story Title  2pt  docs/plan/stories/001-your-slug.md
```

`init` already validated the zone once as its self-check. Validate again after every planning
change, then wire it so it runs without being remembered:

```bash
plan init --plan-dir docs/plan --print-hooks > /tmp/plan-hooks.yaml
```

`--print-hooks` writes to stdout with your zone already substituted and writes nothing to your tree,
so it is safe to re-run against a zone that already exists. Merge its entries into your
`.pre-commit-config.yaml`, pin the two `rev` values, and point `--schemafile` at your copy of the
schemas.

Never wire `--rank-fix` into a hook. Validation has to stay falsifiable; a close ceremony runs the
repair explicitly and then validates read-only.

## 7. Gate the heading shapes

The two fixed shapes are gated separately, and there is one precondition that silently disables both
if you miss it. That step is [Gating heading shapes](./gating-heading-shapes.md).

## 8. Start the work

The story exists, so move it:

```console
$ plan move 001 --to doing
docs/plan/lanes/todo.yml     -1 entry
docs/plan/lanes/doing.yml    +1 entry
docs/plan/journal/001.tsv    +1 event  todo -> doing
docs/plan/lanes              ranking repaired
```

A lane change is this verb and never a file edit. An edit changes where the entry sits and records
nothing, and where it sits is only half of what the record can say — when it arrived is the other
half, and the gate now holds the two in agreement.

`journal/` appears with that first transition. An entry that has never moved has no file.

If you want each transition to be its own commit, add the optional block to `.plan-xp.yml`:

```yaml
commit:
  type: docs
  scope: plan
```

Both keys are required whenever the block is present and neither has a default, because the commit
convention is yours. Without it, `move` writes the record and commits nothing.

## 9. Confirm it is live

Every step above is gated in plan-xp's own suite, by `test/journey.bats`, which installs into a
temporary prefix and walks this sequence against the installation: `init`, the emitted payload, a
story written the way `docs/plan/AGENTS.md` teaches, the gate, `plan next` naming that story, and the
transition above leaving exactly one event behind. Each leg was seen to fail with its subject broken,
so the sequence is proven rather than asserted.

What that test cannot prove is that the hooks landed in your `.pre-commit-config.yaml` and select
your files. A hook that never selected a file is indistinguishable from a passing one, so break
something once and watch it fail:

```console
$ sed -i 's/^lane: todo$/lane: nonsense/' docs/plan/lanes/todo.yml
$ plan validate
docs/plan/lanes/todo.yml: lane: 'nonsense' does not match the file name 'todo'
$ git checkout docs/plan/lanes/todo.yml
```

## Where to go next

- [The plan record](../explanation/plan-record.md) — why the record is shaped this way.
- [Writing a story](./writing-a-story.md) — how to write one that is worth reviewing.
- [Review checklist](../reference/review-checklist.md) — what to check before a planning change
  merges, including everything no gate covers.

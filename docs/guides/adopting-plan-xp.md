# Adopting plan-xp

Put a working, gated plan zone in your project. Finish this and `check-plan` passes on a record you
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
$ check-plan --help
usage: check-plan [--rank-fix|--rank-slots] PLAN_DIR
```

The data directory is `$PREFIX/share/plan-xp/`, holding `schema/`, `init/`, and `example/`. With a
Nix profile install that is `~/.nix-profile/share/plan-xp/`; with `./install.sh` as a normal user it
is `~/.local/share/plan-xp/`.

## 2. Decide where the zone sits

Two values, and there are no defaults because plan-xp does not assume a layout:

- `docs_root` — from your project root to your documentation directory. Often `docs`, sometimes
  `_docs`, sometimes something else.
- `plan_zone` — from there to the zone. Usually `plan`.

Write them down now; step 3 uses them and step 6 gates on them.

## 3. Copy the scaffold

```bash
PLAN_XP_DATA="$(dirname "$(dirname "$(command -v check-plan)")")/share/plan-xp"
ZONE="docs/plan"     # your <docs_root>/<plan_zone>

mkdir -p "$ZONE"/{lanes,stories}
cp "$PLAN_XP_DATA"/init/{charter.md,config.yml,open-questions.md,README.md} "$ZONE/"
cp "$PLAN_XP_DATA"/init/lanes/*.yml "$ZONE/lanes/"
```

All five lane files exist even though four are empty. A missing lane file is a failure, not an empty
lane.

Do not create `epics/` yet. Create it when a goal outgrows one story.

## 4. Fill in the config and the charter

Edit `$ZONE/config.yml`. Replace both path values with the ones from step 2, and set a real
iteration anchor.

```yaml
docs_root: docs
plan_zone: plan
iteration:
  start: "2026-08-17"
  length_days: 14
```

Edit `$ZONE/charter.md`: what the project is for, the pillars every story is judged against, the
no-gos. The placeholders are angle-bracketed, so anything you leave unedited is obvious.

Fix the `yaml-language-server` modelines to point at wherever you keep the schemas. They are editor
convenience; the hook in step 6 is what is authoritative.

## 5. Write the first story

```bash
cp "$PLAN_XP_DATA"/init/templates/story.md "$ZONE/stories/001-your-slug.md"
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
    needs: []
```

The id and the slug must match the filename in both directions.

`Governed by` and `Amends` reference documents your project already owns. Which documents, and in
what shape, is [Wiring your project's documents](./wiring-your-project-docs.md).

## 6. Gate it

```bash
check-plan "$ZONE"
```

Fix whatever it names, then wire it so it runs without being remembered. Start from the shipped
fragment, which carries a placeholder rather than a false default:

```bash
cp "$PLAN_XP_DATA"/init/pre-commit-plan-hooks.yaml /tmp/plan-hooks.yaml
sed -i "s#<PLAN_ZONE>#$ZONE#g" /tmp/plan-hooks.yaml
```

Then merge its entries into your `.pre-commit-config.yaml`, pin the two `rev` values, and point
`--schemafile` at your copy of the schemas.

Never wire `--rank-fix` into a hook. Validation has to stay falsifiable; a close ceremony runs the
repair explicitly and then validates read-only.

## 7. Gate the heading shapes

The two fixed shapes are gated separately, and there is one precondition that silently disables both
if you miss it. That step is [Gating heading shapes](./gating-heading-shapes.md).

## 8. Confirm it is live

Prove each gate fails before you trust it. A hook that never selected a file is indistinguishable
from a passing one.

```console
$ sed -i 's/^lane: todo$/lane: nonsense/' docs/plan/lanes/todo.yml
$ check-plan docs/plan
docs/plan/lanes/todo.yml: lane: 'nonsense' does not match the file name 'todo'
$ git checkout docs/plan/lanes/todo.yml
```

## Where to go next

- [The plan record](../explanation/plan-record.md) — why the record is shaped this way.
- [Writing a story](./writing-a-story.md) — how to write one that is worth reviewing.
- [Review checklist](../reference/review-checklist.md) — what to check before a planning change
  merges, including everything no gate covers.

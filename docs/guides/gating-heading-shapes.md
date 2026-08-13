# Gating heading shapes

Wire the two fixed heading shapes into your hook runner. Finish this and a story or an epic missing
a heading fails before it merges.

There is one precondition that silently disables both gates if you miss it, so it comes first.

## 1. Remove MD043 from your general markdownlint config

Your project's general `.markdownlint-cli2.jsonc` must not mention `MD043` at any value, including
`false`.

That configuration is merged over the dedicated files below and would override them without any
diagnostic. A gate that has been silently disabled is worse than no gate, because the record looks
checked.

```console
$ grep -c MD043 .markdownlint-cli2.jsonc
0
```

## 2. Land both configurations

`MD043` takes one `headings` array, so two shapes need two files and two hook entries. There is no
way to express both in one.

```bash
plan init --plan-dir docs/plan --markdownlint
```

All three together or none: `--markdownlint` writes the two configs into `.markdownlint/`, checks the
precondition above and refuses when a discovered config already sets `MD043`, and prints the hook
entries that make the configs into gates. Two configs with no hook entries is a shape nothing
enforces, and a reader who copied only the configs would believe otherwise.

Like every other path `init` writes, an existing config is reported and left alone.

## 3. Add the hook entries

`--markdownlint` printed them, with your zone already substituted. `plan init --plan-dir <path>
--print-hooks` prints the full fragment on its own, writes nothing, and is safe to re-run against a
zone that already exists.

There is no default zone in either, for the same reason the config has none.

```yaml
- repo: https://github.com/DavidAnson/markdownlint-cli2
  rev: <pinned-version>
  hooks:
    - id: markdownlint-cli2
      alias: md-story
      name: markdownlint (story heading shape)
      files: '^docs/plan/stories/[^/]+\.md$'
      args: ['--config', '.markdownlint/story.markdownlint-cli2.jsonc']

    - id: markdownlint-cli2
      alias: md-epic
      name: markdownlint (epic heading shape)
      files: '^docs/plan/epics/[^/]+\.md$'
      args: ['--config', '.markdownlint/epic.markdownlint-cli2.jsonc']
```

Add the epic entry only once `epics/` contains a file. A hook whose `files:` pattern matches nothing
is an error under pre-commit's own `check-hooks-apply`.

Under another runner, select the same files explicitly:

```bash
markdownlint-cli2 --config .markdownlint/story.markdownlint-cli2.jsonc "docs/plan/stories/*.md"
markdownlint-cli2 --config .markdownlint/epic.markdownlint-cli2.jsonc "docs/plan/epics/*.md"
```

## 4. Prove each gate is live

Do this once per shape. A hook that never selected a file is indistinguishable from a passing one,
and this is the step that tells the two apart.

Add a heading the array does not permit, run the dedicated hook, and confirm `MD043` names it.

```console
$ printf '\n## Nonsense\n' >> docs/plan/stories/007-rate-limit.md
$ pre-commit run md-story --all-files
markdownlint (story heading shape).............................Failed
docs/plan/stories/007-rate-limit.md:45 MD043/required-headings Required heading structure
$ git checkout docs/plan/stories/007-rate-limit.md
```

Repeat for `md-epic`. Remove each probe only after its gate has failed as intended.

## What this gate does and does not prove

It proves every required heading is present and no extra one was added.

It does not prove any of them was filled in. An empty `Acceptance` section passes this gate, and
catching it is a review responsibility; see the
[review checklist](../reference/review-checklist.md).

The linter covers one thing this gate cannot: a `story` or a `spike` must carry a fenced block under
`Example`, which `MD043` has no way to express.

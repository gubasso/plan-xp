# dprint moves a task-list marker off a placeholder item

An external formatter bug that bites the story template, recorded here because this project ships
that template and a reader who reformats it will hit the same thing.

| Field        | Value                                             |
| ------------ | ------------------------------------------------- |
| Id           | `KI-0001`                                         |
| Component    | dprint markdown plugin                            |
| Affected     | 0.22.0, the version pinned in `dprint.json`       |
| Severity     | cosmetic, but silently corrupts a shipped payload |
| Status       | `masked` — open upstream, worked around here      |
| Revalidate   | on every `dprint` version bump in `dprint.json`   |
| Last checked | 2026-08-12                                        |

## Symptom

Formatting a GFM task list whose first item is an angle-bracketed placeholder moves the unchecked
marker off that item and onto a later one.

```markdown
- <Implementation task.>
- <Another task.>
```

becomes, after a format pass:

```markdown
- <Implementation task.>
- <Another task.>
```

The first item stops being a task, which changes what the template means: it is now a bullet the
reader is not prompted to tick.

## Why it matters here

`share/init/templates/story.md` carries exactly that shape under `Tasks`, and the whole point of a
template is that what a reader copies is what was written.

## Workaround

`share/init/` is listed in `excludes` in `dprint.json`, so the formatter never touches the payload.

That is stronger than the alternative of wrapping the block in a `dprint-ignore` fence: the payload
files are real files rather than fenced blocks inside a markdown document, so there is no fence to
put an ignore comment on, and excluding the directory also protects every other file a future
scaffold adds without anyone having to remember.

The trade is that the payload is not format-checked. It is schema-checked and linter-checked
instead — every lane file and config under `share/init/` is validated by the same hooks that validate
the worked example — so what is lost is style consistency, not correctness.

## What would close this

An upstream fix in the dprint markdown plugin, after which the `excludes` entry can be reconsidered.
Re-check the pinned version's behaviour before removing it, and re-check by running the formatter
rather than by reading a changelog.

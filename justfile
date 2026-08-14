# Justfile — task runner for plan-xp.
# Every recipe runs inside the pinned Nix devShell (see flake.nix) so the
# toolchain matches CI and local runs.
#
# This project ships executables and the documents that specify them, and
# AGENTS.md requires every shipped artifact to be proven by a gate rather than
# asserted. This file and `.pre-commit-config.yaml` are where those gates live:
# `test` holds the proof, and `check` is what CI calls.

# The shell this project ships, named once. Both arms of `test-shell` read this
# list, so a source root cannot be added to one gate and forgotten by the other.
shell_src := "bin lib libexec install.sh uninstall.sh install-common.sh completions/plan.bash"

# List available recipes.
default:
    @just --list

# Format markdown and JSON with dprint.
fmt:
    nix develop --command dprint fmt

# Lint: editorconfig conformance plus the full pre-commit hook set.
lint:
    nix develop --command editorconfig-checker
    nix develop --command pre-commit run --all-files

# Verify every executable artifact and every record this project ships.
test: test-schema test-shell test-linter test-bats test-man test-dist

#   1. both schemas are valid JSON Schema draft 2020-12
#   2. every lane file and config in the repository satisfies them — the worked
#      example, this project's own plan zone, and the files `init` will emit
[doc('Gate: both schemas, and every lane and config file, against draft 2020-12.')]
test-schema:
    nix develop --command check-jsonschema --check-metaschema \
        share/schema/plan-lane.schema.json \
        share/schema/plan-config.schema.json \
        share/schema/plan-epic.schema.json \
        share/schema/plan-epics.schema.json \
        share/schema/plan-epic-list.schema.json
    nix develop --command check-jsonschema \
        --schemafile share/schema/plan-lane.schema.json \
        share/example/docs/plan/lanes/backlog.yml \
        share/example/docs/plan/lanes/todo.yml \
        share/example/docs/plan/lanes/doing.yml \
        share/example/docs/plan/lanes/review.yml \
        share/example/docs/plan/lanes/closed.yml \
        share/init/lanes/backlog.yml \
        share/init/lanes/todo.yml \
        share/init/lanes/doing.yml \
        share/init/lanes/review.yml \
        share/init/lanes/closed.yml \
        docs/plan/lanes/backlog.yml \
        docs/plan/lanes/todo.yml \
        docs/plan/lanes/doing.yml \
        docs/plan/lanes/review.yml \
        docs/plan/lanes/closed.yml
    nix develop --command check-jsonschema \
        --schemafile share/schema/plan-config.schema.json \
        share/example/.plan-xp.yml \
        share/init/plan-xp.yml \
        .plan-xp.yml

#   3. every shipped shell file is shellcheck-clean and canonically formatted.
#      The installers and the completion are shipped files too: the completion is
#      installed onto the user's system and the installer pair is how a non-Nix
#      user gets the program at all.
#
#      shellcheck has no discovery of its own, so the file list comes from
#      `shfmt -f`, which walks the same roots and answers by shebang and
#      extension. A hand-written enumeration is the failure this avoids: a new
#      command file under `libexec/commands/` is installed by the glob in
#      `install-common.sh` and formatted by the arm below, while an enumeration
#      goes on naming the files it was written with and reports green. The
#      ladder is shellchecked but deliberately not formatted, so it is named
#      explicitly.
[doc('Gate: every shipped shell file is shellcheck-clean and canonically formatted.')]
test-shell:
    nix develop --command bash -c 'set -euo pipefail; \
        files="$(shfmt -f {{ shell_src }})"; \
        [ -n "$files" ] || { printf "no shell files discovered under: {{ shell_src }}\n" >&2; exit 1; }; \
        printf "%s\n" "$files" \
            | xargs shellcheck docs/plan/stories/011-plan-graph/graph-ladder'
    nix develop --command shfmt -d -i 2 -ci -bn -s {{ shell_src }}

#   4. the linter accepts the worked example, and this project's own plan zone
#      passes the linter this project ships — which is the dogfooding test
[doc('Gate: the linter accepts the worked example and this repository plan zone.')]
test-linter:
    nix develop --command bin/plan validate share/example/docs/plan
    nix develop --command bin/plan validate docs/plan
    nix develop --command bin/plan fix --slots docs/plan

#   5. the behavioural suite: cross-file rules, the writer's guarantees, the
#      host-binding resolution, the command surface, the installer, and the
#      heading-shape invariant whose two failure modes both report green.
#
#      The directory is the selection, so a new file is part of this gate the
#      moment it is written. One of them, test/journey.bats, installs into a
#      temporary prefix and drives the adoption sequence against that
#      installation rather than against this checkout, and asserts the checkout
#      is unchanged when it ends.
[doc('Gate: the behavioural suite, the adoption journey, and the repository invariants.')]
test-bats:
    nix develop --command bats test/

#   6. the man page source compiles. It is shipped rendered, so a source that
#      scdoc rejects is a shipped artifact that fails at package time rather than
#      here. The output is discarded: `build` is what writes it.
[doc('Gate: the man page source compiles.')]
test-man:
    nix develop --command bash -c 'set -euo pipefail; scdoc < man/plan.1.scd > /dev/null'

#   7. the release archive carries the record and nothing local. `dist` selects
#      from the committed tree, so an ignored file cannot enter by construction —
#      but a construction is an argument, and this project gates rather than
#      argues. Both halves are asserted: nothing the repository ignores is in the
#      archive, and the files the gates above read are.
#
#      `--no-index` is what makes the first half real. Without it `check-ignore`
#      reports nothing for a tracked path, and every member of a `git archive`
#      is tracked — so the check would answer "clean" for any input and gate
#      nothing. The one ignored file that can reach a release is one that was
#      force-added and committed, and `--no-index` is the only way to see it.
#      The answer is confined to what this repository declares, which takes two
#      steps because a gate that depends on one machine's local state is not a
#      gate. `core.excludesFile=/dev/null` drops the contributor's global ignore
#      list, and `--verbose` names the source of each match so a match owned by
#      `.git/info/exclude` can be dropped too: that file is per-clone and never
#      committed, so a private pattern there would fail a release that a clean
#      CI clone of the same commit accepts. What survives both is a match from a
#      committed `.gitignore`, which every contributor sees.
#
#      The status is read rather than discarded: 1 is the documented "nothing
#      matched", 0 means matches were printed, and anything above 1 is
#      `check-ignore` itself failing, which must not read as a clean archive.
#      The `|| true` further down covers only `grep` finding no line to keep,
#      which is the ordinary "every match was local" case and not an error.
#
#      A tree with no `.git` is not a failure here. The archive is cut from a
#      clone, so an unpacked tarball proving itself has no release to inspect and
#      says so rather than reporting a gate it did not run.
[doc('Gate: the release archive carries the record and no ignored file.')]
test-dist:
    nix develop --command bash -c 'set -euo pipefail; \
        git rev-parse --git-dir > /dev/null 2>&1 || { \
            printf "not a git checkout: the release archive is cut from a clone, so there is nothing to inspect here\n" >&2; \
            exit 0; }; \
        just dist > /dev/null; \
        version="$(tr -d "[:space:]" < VERSION)"; \
        members="$(tar -tzf "dist/plan-xp-$version.tar.gz")"; \
        candidates="$(printf "%s\n" "$members" | grep -v "^man/plan\.1$")"; \
        status=0; \
        matches="$(printf "%s\n" "$candidates" \
            | git -c core.excludesFile=/dev/null check-ignore --no-index --verbose --stdin)" || status=$?; \
        [ "$status" -le 1 ] || { printf "git check-ignore failed with status %s\n" "$status" >&2; exit 1; }; \
        ignored=""; \
        [ -z "$matches" ] || ignored="$(printf "%s\n" "$matches" \
            | grep -v "^\.git/info/exclude:" | cut -f2- || true)"; \
        [ -z "$ignored" ] || { printf "release archive carries ignored paths:\n%s\n" "$ignored" >&2; exit 1; }; \
        for path in flake.nix flake.lock justfile VERSION man/plan.1 \
            .pre-commit-config.yaml .markdownlint/story.markdownlint-cli2.jsonc \
            install.sh uninstall.sh install-common.sh \
            .plan-xp.yml share/schema/plan-lane.schema.json; do \
            printf "%s\n" "$members" | grep -Fxq "$path" || { \
                printf "release archive is missing %s\n" "$path" >&2; exit 1; }; \
        done'

# Build the man page. Nothing is compiled: plan-xp ships scripts.
build:
    nix develop --command bash -c 'set -euo pipefail; scdoc < man/plan.1.scd > man/plan.1'

#   ADR-0017 makes install-common.sh the only place the install layout is
#   written, so every path into an installation goes through these two scripts:
#   this recipe, and a packager calling them directly with DESTDIR and PREFIX.
#   They default to a $HOME/.local prefix and carry an ownership guard over the
#   destinations that live in shared directories.
[doc('Install this checkout under ~/.local, the way a non-Nix user would.')]
install:
    nix develop --command ./install.sh

# Remove exactly the paths the install manifest records.
uninstall:
    nix develop --command ./uninstall.sh

# Replace an installation with this checkout.
reinstall: uninstall install

#   The tarball a packager unpacks. It carries the installer pair and
#   install-common.sh, because those are what an install from a release tarball
#   runs, and it carries the gates too: `nix develop` needs `flake.nix` and
#   `flake.lock`, `test-bats` reads `.markdownlint/` and `.pre-commit-config.yaml`,
#   and `test-linter` reads `docs/plan/`, so an archive holding only the program
#   ships a `just test` that cannot run.
#
#   The selection is the committed record, taken by `git archive`. Neither of the
#   two obvious alternatives is safe: an enumeration goes on naming the files it
#   was written with, and an exclusion list has to keep pace with `.gitignore` or
#   it sweeps up whatever a working tree happens to hold — an `.env`, a draft, a
#   coverage directory. Selecting from the record makes a file that was never
#   committed unable to enter the archive at all, which is the property that
#   matters for a file nobody meant to publish. The rendered man page is the one
#   deliberate exception, appended because it is generated and therefore ignored.
#
#   The archive is what HEAD holds, not what the working tree holds. That is what
#   `git archive` means, and a release is cut from a commit.
[doc('Build the release tarball under dist/.')]
dist: build
    nix develop --command bash -c 'set -euo pipefail; \
        version="$(tr -d "[:space:]" < VERSION)"; \
        mkdir -p dist; \
        tarball="dist/plan-xp-$version.tar"; \
        git archive --format=tar HEAD > "$tarball"; \
        tar --append -f "$tarball" man/plan.1; \
        gzip -9 -f "$tarball"; \
        printf "%s.gz\n" "$tarball"'

# Remove the generated man page and the release tarballs.
clean:
    rm -f man/plan.1
    rm -rf dist

# Format, then lint, then verify every shipped artifact.
check: fmt lint test

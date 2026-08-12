# Justfile — task runner for plan-xp.
# Every recipe runs inside the pinned Nix devShell (see flake.nix) so the
# toolchain matches CI and local runs.
#
# This project ships executables and the documents that specify them. ADR-0009
# requires every shipped artifact to be proven by a gate rather than asserted, so
# `test` is where that proof lives and `check` is what CI calls.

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
test: test-schema test-shell test-linter test-bats

#   1. both schemas are valid JSON Schema draft 2020-12
#   2. every lane file and config in the repository satisfies them — the worked
#      example, this project's own plan zone, and the files `init` will emit
test-schema:
    nix develop --command check-jsonschema --check-metaschema \
        share/schema/plan-lane.schema.json \
        share/schema/plan-config.schema.json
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
        share/example/docs/plan/config.yml \
        share/init/config.yml \
        docs/plan/config.yml

#   3. every shipped shell file is shellcheck-clean and canonically formatted.
#      The installers and the completion are shipped files too: the completion is
#      installed onto the user's system and the installer pair is how a non-Nix
#      user gets the program at all. This list matches the `files:` pattern of the
#      shellcheck and shfmt hooks, because a case narrower than its hook is a gate
#      that passes in CI and fails on commit.
test-shell:
    nix develop --command shellcheck bin/plan bin/check-plan lib/helpers.sh \
        lib/loader.sh lib/core.sh libexec/commands/cmd_help.sh \
        libexec/commands/cmd_version.sh \
        install.sh uninstall.sh install-common.sh \
        completions/plan.bash \
        docs/plan/stories/011-plan-graph/graph-ladder
    nix develop --command shfmt -d -i 2 -ci -bn -s bin lib libexec \
        install.sh uninstall.sh install-common.sh completions/plan.bash

#   4. the linter accepts the worked example, and this project's own plan zone
#      passes the linter this project ships — which is the dogfooding test
test-linter:
    nix develop --command bin/check-plan share/example/docs/plan
    nix develop --command bin/check-plan docs/plan
    nix develop --command bin/check-plan --rank-slots docs/plan

#   5. the behavioural suite: cross-file rules, the writer's guarantees, the
#      host-binding resolution, the command surface, and the installer
test-bats:
    nix develop --command bats test/

# Build the man page. Nothing is compiled: plan-xp ships scripts.
build:
    nix develop --command make man

# Format, then lint, then verify every shipped artifact.
check: fmt lint test

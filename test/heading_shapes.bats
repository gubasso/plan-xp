#!/usr/bin/env bats
# The heading-shape contract, asserted against the configuration that carries it.
#
# MD043 is the rule that pins a story and an epic to a fixed heading sequence,
# and its wiring has two silent failure modes. Naming MD043 in a discovered
# config at any value, including false, disables both shapes without a
# diagnostic, because that config is merged over the shape files. A shape file
# that no hook names is never loaded at all. Both modes report green, so neither
# is visible to the hook run that is supposed to catch them — which is why the
# invariant is asserted here rather than left to a comment.

setup() {
  load 'test_helper/common-setup'
  _common_setup
}

# A `//` line comment is where MD043 is legitimately discussed, so the assertion
# has to read the configuration rather than the file. Truncating each line at its
# first `//` is enough for that: it can only remove a mention, never invent one.
strip_jsonc_comments() {
  sed -e 's://.*::' "$1"
}

# markdownlint-cli2 discovers a config by name, in the directory of each file it
# lints and in that directory's ancestors. Only those names are merged over the
# shape files; a shape file is loaded by an explicit --config and carries a
# prefix that no discovery name matches.
discovered_configs() {
  find "$PROJECT_DIR" -type d -name .git -prune -o -type f \
    \( -name '.markdownlint.yaml' -o -name '.markdownlint.yml' \
    -o -name '.markdownlint.json' -o -name '.markdownlint.jsonc' \
    -o -name '.markdownlint.js' -o -name '.markdownlint.cjs' \
    -o -name '.markdownlint.mjs' \
    -o -name '.markdownlint-cli2.jsonc' -o -name '.markdownlint-cli2.yaml' \
    -o -name '.markdownlint-cli2.cjs' -o -name '.markdownlint-cli2.mjs' \) \
    -print | sort
}

# The two shape files this project gates itself with, and the two it ships for an
# adopting project to copy.
shape_configs() {
  find "$PROJECT_DIR/.markdownlint" "$PROJECT_DIR/share/init/markdownlint" \
    -type f -name '*.markdownlint-cli2.jsonc' -print | sort
}

# The `##` entries of a shape's MD043 array, in order. The leading `*` matches the
# title, which is per-document and not part of the fixed sequence.
shape_headings() {
  headings_block "$1" | sed -n 's/^"\(## .*\)",\?$/\1/p'
}

# The method document teaches each sequence as a fenced block of bare `## `
# lines. The story block is the first, the epic block the second — they are the
# only two fenced blocks in the file whose every line starts with `## `.
taught_headings() { # taught_headings <file> <story|epic>
  local want=1
  [ "$2" = story ] || want=2
  awk -v want="$want" '
    /^```/ {
      if (!inside) { inside = 1; pure = 1; buf = ""; next }
      inside = 0
      if (pure && buf != "") { if (++n == want) { printf "%s", buf; exit } }
      next
    }
    inside { if ($0 !~ /^## /) pure = 0; buf = buf $0 "\n" }
  ' "$1"
}

headings_block() {
  strip_jsonc_comments "$1" |
    awk '/"headings"/ { grab = 1 } grab { print } grab && /\]/ { exit }' |
    sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

@test "shapes: at least one discovered config and both shape files exist" {
  # An assertion that selects nothing passes for the wrong reason, so the
  # discovery the other cases depend on is proven to have found something first.
  local -a discovered shapes
  mapfile -t discovered < <(discovered_configs)
  mapfile -t shapes < <(shape_configs)

  [ "${#discovered[@]}" -ge 1 ]
  assert_equal "${#shapes[@]}" 4
}

@test "shapes: no discovered markdownlint config names MD043" {
  local config offending=''
  while IFS= read -r config; do
    if strip_jsonc_comments "$config" | grep -q 'MD043'; then
      offending+="${config#"$PROJECT_DIR"/}"$'\n'
    fi
  done < <(discovered_configs)

  assert_equal "$offending" ''
}

@test "shapes: every shape config supplies an MD043 headings array" {
  local config block
  while IFS= read -r config; do
    block="$(headings_block "$config")"
    [ -n "$block" ] || fail "no headings array in ${config#"$PROJECT_DIR"/}"
    printf '%s\n' "$block" | grep -q '^"## ' ||
      fail "headings array is empty in ${config#"$PROJECT_DIR"/}"
    strip_jsonc_comments "$config" | grep -q '"MD043"' ||
      fail "no MD043 rule in ${config#"$PROJECT_DIR"/}"
  done < <(shape_configs)
}

@test "shapes: every shape config is named by a hook entry" {
  # A shape file is only a gate once some hook loads it, and the two sets of
  # shape files answer to different hook files: this repository's own, and the
  # entries an adopting project copies. The payload names its files by the path
  # they land on, so the match is on the basename.
  local config base hooks
  while IFS= read -r config; do
    base="${config##*/}"
    case "$config" in
      "$PROJECT_DIR"/share/init/*) hooks="$PROJECT_DIR/share/init/pre-commit-plan-hooks.yaml" ;;
      *) hooks="$PROJECT_DIR/.pre-commit-config.yaml" ;;
    esac
    grep -q -- "--config'*,* *'*[^ ]*$base" "$hooks" ||
      fail "no hook in ${hooks#"$PROJECT_DIR"/} names $base"
  done < <(shape_configs)
}

@test "shapes: a document written from the shipped template satisfies the shape" {
  # The templates are the first document an adopting project writes, and the
  # markdownlint hooks that would judge them are scoped to a plan zone, which
  # `share/init` is not. So nothing else proves the seed passes the contract it
  # seeds, and a template that drifts from its shape hands every adopter a file
  # that fails on first commit.
  local kind
  for kind in story epic; do
    assert_equal \
      "$(grep '^## ' "$PROJECT_DIR/share/init/templates/$kind.md")" \
      "$(shape_headings "$PROJECT_DIR/.markdownlint/$kind.markdownlint-cli2.jsonc")"
  done
}

@test "shapes: the shipped payload seeds the shape this project gates itself with" {
  # The payload exists so an adopting project gets this project's contract. If
  # the two arrays drift, plan-xp stops dogfooding what it ships and neither copy
  # reports the disagreement.
  local kind
  for kind in story epic; do
    assert_equal \
      "$(headings_block "$PROJECT_DIR/.markdownlint/$kind.markdownlint-cli2.jsonc")" \
      "$(headings_block "$PROJECT_DIR/share/init/markdownlint/$kind.markdownlint-cli2.jsonc")"
  done
}

@test "shapes: the taught shape matches the gated shape" {
  # The method document ships into an adopting project and is the only statement
  # of the sequence a reader there has. If it drifts from the array that gates
  # them, every story they write from it fails on first commit and the document
  # is why. The fenced blocks are compared against the shape configs directly.
  local taught
  for kind in story epic; do
    taught="$(taught_headings "$PROJECT_DIR/share/init/AGENTS.md" "$kind")"
    [ -n "$taught" ] || fail "no $kind heading block in the shipped method document"
    assert_equal "$taught" \
      "$(shape_headings "$PROJECT_DIR/.markdownlint/$kind.markdownlint-cli2.jsonc")"
  done
}

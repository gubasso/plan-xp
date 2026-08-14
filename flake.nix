{
  description = "plan-xp — a plan zone you can validate, for a project whose docs you own";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  # This flake provides one thing: the development environment. The gates live in
  # the justfile and .pre-commit-config.yaml, and the install layout lives in the
  # installer pair (ADR-0017). See ADR-0030.
  outputs =
    { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        version = builtins.replaceStrings [ "\n" ] [ "" ] (builtins.readFile ./VERSION);

        # bats and its three assertion libraries, from one pin (ADR-0014).
        batsWith = pkgs.bats.withLibraries (p: [
          p.bats-support
          p.bats-assert
          p.bats-file
        ]);
      in
      {
        # Every `language: system` hook resolves off the ambient PATH and gets no
        # environment of its own, so each one needs a named provider here
        # (ADR-0016). A tool removed from this list is a gate that passes only
        # where the caller happens to have it installed.
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.just
            pkgs.pre-commit
            pkgs.git
            pkgs.dprint
            pkgs.editorconfig-checker

            # Node for the markdownlint-cli2 hook: with node+npm on PATH,
            # pre-commit uses `language_version: system` instead of a nodeenv
            # download that cannot exec on a Nix host.
            pkgs.nodejs

            # Hooks pinned to a `-system` id or overridden to `language: system`,
            # because their upstream language builds or downloads a binary that
            # will not run here. .pre-commit-config.yaml holds the detail.
            pkgs.typos
            pkgs.committed
            pkgs.lychee
            pkgs.ripsecrets

            # The gate toolchain `just test` and the hooks invoke.
            pkgs.check-jsonschema
            pkgs.shellcheck
            pkgs.shfmt
            batsWith
            pkgs.scdoc

            # Optional at runtime under ADR-0012, so it is here to be tested and
            # absent from an installation to stay optional.
            pkgs.gum

            # The changelog is generated from conventional commits.
            pkgs.git-cliff

            # For the uses that come after the shell is entered: `direnv exec .`
            # as the non-interactive wrapper, and a nix-direnv pinned with
            # everything else rather than taken from the host.
            pkgs.direnv
            pkgs.nix-direnv
          ];

          shellHook = ''
            export PLAN_XP_SCHEMA_DIR="$PWD/share/schema"
            echo "plan-xp dev shell ready (v${version})"
          '';
        };
      }
    );
}

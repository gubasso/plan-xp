{
  description = "plan-xp — a plan zone you can validate, for a project whose docs you own";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        version = builtins.replaceStrings [ "\n" ] [ "" ] (builtins.readFile ./VERSION);

        # bats plus the three assertion libraries, resolved from the same pinned
        # nixpkgs as everything else. Git submodules are the upstream convention
        # and are deliberately not used: the flake already pins these, and a
        # submodule would be a second pin of one dependency that can disagree.
        batsWith = pkgs.bats.withLibraries (p: [
          p.bats-support
          p.bats-assert
          p.bats-file
        ]);

        # The runtime is bash, coreutils, grep, sed and awk. Nothing here is a
        # build step: the package is a copy plus a man page, because plan-xp
        # ships scripts a reader can read rather than a compiled artifact.
        plan-xp = pkgs.stdenv.mkDerivation {
          pname = "plan-xp";
          inherit version;
          src = ./.;

          nativeBuildInputs = [ pkgs.scdoc pkgs.makeWrapper ];
          buildInputs = [ pkgs.bash ];

          dontConfigure = true;

          buildPhase = ''
            runHook preBuild
            scdoc < man/plan.1.scd > man/plan.1
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            make install PREFIX="$out" DESTDIR=
            runHook postInstall
          '';

          # The two entry points resolve their libraries from their own location,
          # so they need no wrapper. They do need the runtime on PATH when the
          # caller's environment is minimal, which is what this adds.
          postFixup = ''
            for exe in "$out/bin/plan" "$out/bin/check-plan"; do
              wrapProgram "$exe" --prefix PATH : ${
                pkgs.lib.makeBinPath [ pkgs.coreutils pkgs.gnugrep pkgs.gnused pkgs.gawk pkgs.findutils ]
              }
            done
          '';

          meta = with pkgs.lib; {
            description = "A plan zone you can validate, for a project whose docs you own";
            homepage = "https://github.com/gubasso/plan-xp";
            license = with licenses; [ mit asl20 ];
            mainProgram = "plan";
            platforms = platforms.unix;
          };
        };
      in
      {
        packages.default = plan-xp;
        packages.plan-xp = plan-xp;

        apps.default = {
          type = "app";
          program = "${plan-xp}/bin/plan";
        };

        # A consumer that tracks this repository's develop branch gets whatever
        # the branch holds, so the branch has to prove itself. This runs the same
        # surface `just check` runs, which is why CI can call one command.
        checks.default = pkgs.runCommand "plan-xp-check"
          {
            nativeBuildInputs = [
              pkgs.bash
              pkgs.shellcheck
              pkgs.shfmt
              pkgs.check-jsonschema
              batsWith
              pkgs.coreutils
              pkgs.gnugrep
              pkgs.gnused
              pkgs.gawk
              pkgs.findutils
              pkgs.git
            ];
          } ''
          cp -r ${./.} src
          chmod -R u+w src
          cd src

          check-jsonschema --check-metaschema \
            share/schema/plan-lane.schema.json \
            share/schema/plan-config.schema.json
          check-jsonschema --schemafile share/schema/plan-lane.schema.json \
            share/example/docs/plan/lanes/*.yml docs/plan/lanes/*.yml
          check-jsonschema --schemafile share/schema/plan-config.schema.json \
            share/example/docs/plan/config.yml docs/plan/config.yml
          check-jsonschema --schemafile share/schema/plan-lane.schema.json \
            share/init/lanes/*.yml

          shellcheck bin/plan bin/check-plan lib/*.sh libexec/commands/*.sh
          shfmt -d -i 2 -ci -bn -s bin lib libexec

          bash bin/check-plan share/example/docs/plan
          bash bin/check-plan docs/plan

          bats test/

          touch $out
        '';

        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.just # task runner
            pkgs.pre-commit # per-project git hooks
            pkgs.dprint # markdown formatter
            pkgs.editorconfig-checker # .editorconfig lint
            # Node for the markdownlint-cli2 pre-commit hook. pre-commit's node
            # language falls back to nodeenv, which downloads a generic-glibc
            # node that cannot execute on a Nix host (no /lib64 loader); with
            # node+npm on PATH it uses `language_version: system` instead.
            pkgs.nodejs

            # Tools whose upstream hook is `language: python` but ships a
            # prebuilt, dynamically linked binary in the wheel. Such a binary
            # hard-codes the ELF interpreter /lib64/ld-linux-x86-64.so.2, which
            # does not exist on a Nix host. Taking the tool from here and marking
            # its hook `language: system` removes the failure mode outright.
            #
            # Every `language: system` hook resolves off the ambient PATH and
            # gets no environment of its own, so each one needs a named provider
            # in this list.
            pkgs.typos
            pkgs.committed

            # This project ships executables, so every one of them is gated here
            # rather than asserted in prose:
            #   check-jsonschema : both schemas against draft 2020-12, and every
            #                      lane file this repository carries against the
            #                      lane schema. It is also the upstream hook an
            #                      adopting project wires up, so the version that
            #                      validates the shipped copy is the version that
            #                      will validate a consumer's.
            #   shellcheck       : the two entry points and every library file.
            #   shfmt            : one canonical shell format, so a reader who
            #                      copies a file does not import a second style.
            #   bats             : the behavioural suite for the linter and the
            #                      command surface.
            #   scdoc            : the man page source is compiled, not shipped
            #                      pre-rendered, so it cannot drift from source.
            pkgs.check-jsonschema
            pkgs.shellcheck
            pkgs.shfmt
            batsWith
            pkgs.scdoc

            # Release wiring: the changelog is generated from conventional
            # commits rather than hand-maintained.
            pkgs.git-cliff
          ];

          shellHook = ''
            export PLAN_XP_SCHEMA_DIR="$PWD/share/schema"
            echo "plan-xp dev shell ready (v${version})"
          '';
        };
      }
    );
}

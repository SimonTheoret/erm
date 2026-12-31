{
  pkgs,
  crane,
  advisory-db,
  toolchains,
  erm,
  integrationTest,
  integrationTestStatic,
}:
let
  inherit (pkgs) lib;
  # The repository. Interpolating it gives its path in the Nix store.
  root = ../..;
  craneLib = (crane.mkLib pkgs).overrideToolchain toolchains.ci;

  args = {
    src = lib.fileset.toSource {
      inherit root;
      fileset = lib.fileset.unions [
        (craneLib.fileset.cargoTomlAndLock root)
        (craneLib.fileset.rust root)
        (lib.fileset.maybeMissing (root + "/.cargo"))
        (root + "/rustfmt.toml")
        (root + "/proptest-regressions")
      ];
    };
    strictDeps = true;
    CARGO_PROFILE = "ci";
    RUSTFLAGS = "-D warnings";
    cargoExtraArgs = "--locked --workspace";
  };
  # Checking needs only the metadata of the dependencies, whereas tests link them.
  checkedDeps = craneLib.buildDepsOnly (
    args
    // {
      cargoCheckExtraArgs = "--all-targets --all-features";
      cargoBuildCommand = "true";
      doCheck = false;
    }
  );
  testedDeps = craneLib.buildDepsOnly (args // { cargoBuildCommand = "true"; });
  # By default, crane outputs the compiled target directory, which nothing reuses after a check.
  checkArgs = args // {
    doInstallCargoArtifacts = false;
  };
in
{
  fmt = import ./fmt.nix { inherit craneLib args; };
  nixfmt = import ./nixfmt.nix { inherit pkgs root; };
  shfmt = import ./shfmt.nix { inherit pkgs root; };
  ruff = import ./ruff.nix { inherit pkgs root; };
  ty = import ./ty.nix { inherit pkgs root; };
  tix = import ./tix.nix { inherit pkgs root; };
  actionlint = import ./actionlint.nix { inherit pkgs root; };
  clippy = import ./clippy.nix {
    inherit craneLib;
    args = checkArgs;
    cargoArtifacts = checkedDeps;
  };
  workspace = import ./workspace.nix {
    inherit craneLib;
    args = checkArgs;
    cargoArtifacts = checkedDeps;
  };
  cargo-audit = import ./cargo-audit.nix { inherit craneLib args advisory-db; };
  cargo-deny = import ./cargo-deny.nix { inherit craneLib args; };
  cargo-vet = import ./cargo-vet.nix { inherit pkgs craneLib args; };
  test = import ./test.nix {
    inherit pkgs craneLib;
    args = checkArgs;
    cargoArtifacts = testedDeps;
  };
}
// lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  coverage = import ./coverage.nix {
    inherit
      pkgs
      crane
      toolchains
      args
      ;
  };
  process-integration = import ./process-integration.nix { inherit pkgs erm; };
  integration = integrationTest;
  integration-static = integrationTestStatic;
}

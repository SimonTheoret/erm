{
  pkgs,
  crane,
  toolchains,
  erm,
  integrationTest,
  integrationTestStatic,
}:
let
  inherit (pkgs) lib;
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
in
{
  fmt = import ./fmt.nix { inherit craneLib args; };
  nixfmt = import ./nixfmt.nix { inherit pkgs; };
  shfmt = import ./shfmt.nix { inherit pkgs; };
  ruff = import ./ruff.nix { inherit pkgs; };
  ty = import ./ty.nix { inherit pkgs; };
  actionlint = import ./actionlint.nix { inherit pkgs; };
  clippy = import ./clippy.nix {
    inherit craneLib args;
    cargoArtifacts = checkedDeps;
  };
  workspace = import ./workspace.nix {
    inherit craneLib args;
    cargoArtifacts = checkedDeps;
  };
  test = import ./test.nix {
    inherit pkgs craneLib args;
    cargoArtifacts = testedDeps;
  };
}
// lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  process-integration = import ./process-integration.nix { inherit pkgs erm; };
  integration = integrationTest;
  integration-static = integrationTestStatic;
}

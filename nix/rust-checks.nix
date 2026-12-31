{
  pkgs,
  crane,
  toolchains,
}:
let
  craneLib = (crane.mkLib pkgs).overrideToolchain toolchains.ci;
  common = {
    src = pkgs.lib.fileset.toSource {
      root = ../.;
      fileset = pkgs.lib.fileset.unions [
        (craneLib.fileset.cargoTomlAndLock ../.)
        (craneLib.fileset.rust ../.)
        (pkgs.lib.fileset.maybeMissing ../.cargo)
        ../scripts/check-workspace.sh
        ../rustfmt.toml
        ../proptest-regressions
      ];
    };
    strictDeps = true;
    CARGO_PROFILE = "ci";
    RUSTFLAGS = "-D warnings";
    cargoExtraArgs = "--locked --workspace";
  };
  # Clippy needs metadata, whereas tests need linked dependency artifacts.
  check =
    args:
    common
    // {
      cargoArtifacts = craneLib.buildDepsOnly (common // args);
      doInstallCargoArtifacts = false;
    };
in
{
  clippy = craneLib.cargoClippy (
    check {
      cargoCheckExtraArgs = "--all-targets --all-features";
      cargoBuildCommand = "true";
      doCheck = false;
    }
    // {
      cargoClippyExtraArgs = "--all-targets --all-features";
    }
  );

  tests = craneLib.cargoTest (
    check {
      cargoBuildCommand = "true";
    }
    // {
      nativeCheckInputs = [ pkgs.cacert ];
      preCheck = "bash scripts/check-workspace.sh ci";
      postCheck = "cargoWithProfile test --locked --workspace --all-features";
    }
  );
}

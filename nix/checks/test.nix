{
  pkgs,
  craneLib,
  args,
  cargoArtifacts,
}:
craneLib.cargoTest (
  args
  // {
    inherit cargoArtifacts;
    doInstallCargoArtifacts = false;
    nativeCheckInputs = [ pkgs.cacert ];
    # The first run uses the default features.
    postCheck = "cargoWithProfile test --locked --workspace --all-features";
  }
)

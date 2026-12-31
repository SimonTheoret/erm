{
  craneLib,
  args,
  cargoArtifacts,
}:
craneLib.cargoClippy (
  args
  // {
    inherit cargoArtifacts;
    doInstallCargoArtifacts = false;
    cargoClippyExtraArgs = "--all-targets --all-features";
  }
)

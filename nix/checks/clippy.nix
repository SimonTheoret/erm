{
  craneLib,
  args,
  cargoArtifacts,
}:
craneLib.cargoClippy (
  args
  // {
    inherit cargoArtifacts;
    cargoClippyExtraArgs = "--all-targets --all-features";
  }
)

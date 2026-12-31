{
  craneLib,
  args,
  cargoArtifacts,
}:
craneLib.mkCargoDerivation (
  args
  // {
    inherit cargoArtifacts;
    pnameSuffix = "-workspace";
    buildPhaseCargoCommand = "bash ${../../scripts/check-workspace.sh} ${args.CARGO_PROFILE}";
  }
)

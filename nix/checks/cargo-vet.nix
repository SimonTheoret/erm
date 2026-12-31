{
  pkgs,
  craneLib,
  args,
}:
craneLib.mkCargoDerivation {
  inherit (args) src;
  cargoArtifacts = null;
  doInstallCargoArtifacts = false;
  pnameSuffix = "-vet";
  nativeBuildInputs = [ pkgs.cargo-vet ];
  # cargo-vet locks the store, so it needs a writable copy.
  buildPhaseCargoCommand = ''
    cp -r --no-preserve=mode ${../../supply-chain} supply-chain
    cargo vet --locked --frozen
  '';
}

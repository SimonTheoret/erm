{
  craneLib,
  args,
  advisory-db,
}:
craneLib.cargoAudit {
  inherit (args) src;
  inherit advisory-db;
  # Finding yanked crates needs the network: `just advisories` does it.
  preBuild = ''
    mkdir -p .cargo
    printf '[yanked]\nenabled = false\n' > .cargo/audit.toml
  '';
  cargoAuditExtraArgs = "--deny unsound";
}

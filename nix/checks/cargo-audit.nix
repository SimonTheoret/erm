{
  craneLib,
  args,
  advisory-db,
}:
craneLib.cargoAudit {
  inherit (args) src;
  inherit advisory-db;
  # Finding yanked crates needs the network: `just advisories` does it.
  cargoAuditExtraArgs = "--ignore yanked --deny unsound";
}

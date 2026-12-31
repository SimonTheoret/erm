{ craneLib, args }:
craneLib.cargoFmt {
  inherit (args) src;
  cargoExtraArgs = "--all";
}

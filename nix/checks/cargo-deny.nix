# Advisories need the network, so `just advisories` checks them.
{ craneLib, args }:
craneLib.cargoDeny {
  inherit (args) src;
  cargoDenyExtraArgs = args.cargoExtraArgs;
  cargoDenyChecks = "--config ${../../deny.toml} bans licenses sources";
}

# This simple derivation exists because udeps requiers a nightly toolchain,
# but we use the stable toolchain, defined in the `rust-toolchain.toml`.
# To avoid modifying the global toolchain, we writer a small wrapper around udeps.
{
  pkgs,
}:
let
  rust = pkgs.rust-bin.selectLatestNightlyWith (toolchain: toolchain.default);

in
pkgs.writeShellApplication {
  name = "udeps";
  runtimeInputs = [
    rust
    pkgs.cargo-udeps
  ];
  text = ''
    cargo-udeps "$@"
  '';
}

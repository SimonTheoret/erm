# Each function takes the package set that provides rust-bin, as crane's overrideToolchain expects.
{ lib }:
let
  toolchain = (lib.importTOML ../rust-toolchain.toml).toolchain;
  minimalWith =
    extra: p:
    p.rust-bin.fromRustupToolchain (
      {
        inherit (toolchain) channel;
        profile = "minimal";
      }
      // extra
    );
in
{
  default = p: p.rust-bin.fromRustupToolchain toolchain;
  ci = minimalWith {
    components = [
      "clippy"
      "rustfmt"
    ];
  };
  coverage = minimalWith { components = [ "llvm-tools-preview" ]; };
  audit = minimalWith { };
  # Only cargo and rustc. A static host also needs the standard library of its target.
  release =
    { stdenv, ... }:
    minimalWith {
      targets = lib.optional stdenv.hostPlatform.isStatic stdenv.hostPlatform.rust.rustcTarget;
    };
}

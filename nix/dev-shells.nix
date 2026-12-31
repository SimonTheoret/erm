{ pkgs, toolchains }:
let
  udeps = import ./udeps.nix { inherit pkgs; };
in
{
  default = pkgs.mkShell {
    buildInputs = [
      (toolchains.default pkgs)
    ]
    ++ (with pkgs; [
      pkg-config
      cargo-audit
      cargo-crev
      cargo-deny
      cargo-expand
      cargo-nextest
      cargo-insta
      cargo-llvm-cov
      cargo-outdated
      cargo-vet
      udeps
      dive
      fd
      gdb
      just
      shfmt
      nixfmt
      actionlint
      sccache
      python315
      ruff
      tix
      ty
    ]);
    RUSTC_WRAPPER = "sccache";
  };
  # For the CI jobs that need the network. cache.nixos.org has all of it, unlike our toolchain.
  online = pkgs.mkShellNoCC {
    packages = with pkgs; [
      cargo
      cargo-crev
      cargo-deny
      just
      rustc
    ];
  };
  # cargo-audit runs cargo. Without the toolchain that built ERM here, the
  # runner's rustup would download another copy.
  audit = pkgs.mkShellNoCC {
    packages = [
      (toolchains.audit pkgs)
      pkgs.cargo-audit
    ];
  };
}

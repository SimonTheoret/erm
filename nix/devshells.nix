{ pkgs, rustCi }:
let
  rust = pkgs.rust-bin.fromRustupToolchainFile ../rust-toolchain.toml;
  udeps = import ./udeps.nix { inherit pkgs; };
in
{
  default = pkgs.mkShell {
    buildInputs = [
      rust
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
      ty
    ]);
    RUSTC_WRAPPER = "sccache";
  };
  # Only what the CI jobs run, so a runner downloads little. Jobs that need
  # no Rust toolchain have their own shell.
  ci = pkgs.mkShell {
    packages = [
      rustCi
    ]
    ++ (with pkgs; [
      cargo-crev
      cargo-deny
      cargo-vet
      fd
      just
      pkg-config
      ruff
      shfmt
      nixfmt
    ]);
  };
  actionlint = pkgs.mkShellNoCC {
    packages = [ pkgs.actionlint ];
  };
  coverage = pkgs.mkShell {
    packages = [
      (pkgs.rust-bin.fromRustupToolchain {
        inherit ((builtins.fromTOML (builtins.readFile ../rust-toolchain.toml)).toolchain) channel profile;
        components = [ "llvm-tools-preview" ];
      })
      pkgs.cargo-llvm-cov
      pkgs.just
      pkgs.python315
    ];
  };
  # cargo-audit runs cargo. Without the toolchain that built ERM here, the
  # runner's rustup would download another copy.
  audit = pkgs.mkShellNoCC {
    packages = [
      (pkgs.rust-bin.fromRustupToolchain {
        inherit ((builtins.fromTOML (builtins.readFile ../rust-toolchain.toml)).toolchain) channel profile;
      })
      pkgs.cargo-audit
    ];
  };
}

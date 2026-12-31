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
      ty
    ]);
    RUSTC_WRAPPER = "sccache";
  };
  # Only what the CI jobs run, so a runner downloads little. Jobs that need
  # no Rust toolchain have their own shell.
  ci = pkgs.mkShell {
    packages = [
      (toolchains.ci pkgs)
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
      (toolchains.coverage pkgs)
      pkgs.cargo-llvm-cov
      pkgs.just
      pkgs.python315
    ];
  };
  # cargo-audit runs cargo. Without the toolchain that built ERM here, the
  # runner's rustup would download another copy.
  audit = pkgs.mkShellNoCC {
    packages = [
      (toolchains.release pkgs pkgs)
      pkgs.cargo-audit
    ];
  };
}

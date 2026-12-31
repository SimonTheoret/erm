# The output holds summary.txt, lcov.info, and html/.
{
  pkgs,
  crane,
  toolchains,
  args,
}:
let
  craneLib = (crane.mkLib pkgs).overrideToolchain toolchains.coverage;
  coverageArgs =
    removeAttrs args [
      "CARGO_PROFILE"
      "RUSTFLAGS"
    ]
    // {
      nativeBuildInputs = [
        pkgs.cargo-llvm-cov
        pkgs.python315
      ];
      SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
    };
  script = "bash ${../../scripts/coverage.sh}";
in
craneLib.mkCargoDerivation (
  coverageArgs
  // {
    pnameSuffix = "-coverage";
    # Coverage instruments the dependencies too, so it cannot reuse those of the other checks.
    cargoArtifacts = craneLib.buildDepsOnly (
      coverageArgs
      // {
        pname = "erm-coverage";
        buildPhaseCargoCommand = "${script} --dependencies-only";
        doCheck = false;
      }
    );
    doInstallCargoArtifacts = false;
    buildPhaseCargoCommand = ''
      cp -r ${../../tests} tests
      ${script}
    '';
    installPhaseCommand = ''
      mkdir "$out"
      cp -r "''${CARGO_TARGET_DIR:-target/coverage}"/{summary.txt,lcov.info,html} "$out"
    '';
  }
)

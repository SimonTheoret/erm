{
  pkgs,
  crane,
  toolchains,
  erm,
  integrationTest,
  integrationTestStatic,
}:
let
  inherit (pkgs) lib;
  rustChecks = import ./rust-checks.nix { inherit pkgs crane toolchains; };
in
rustChecks
// {
  formatting =
    pkgs.runCommand "erm-format"
      {
        nativeBuildInputs = [
          (toolchains.ci pkgs)
          pkgs.fd
          pkgs.nixfmt
          pkgs.shfmt
          pkgs.ruff
          pkgs.just
        ];
      }
      ''
        cp -r ${../.} source
        chmod -R u+w source
        cd source
        just format-check
        touch "$out"
      '';

  actionlint =
    pkgs.runCommand "erm-actionlint"
      {
        nativeBuildInputs = [ pkgs.actionlint ];
      }
      ''
        cp -r ${../.github} .github
        # Enable project discovery and validation of local composite actions.
        mkdir .git
        actionlint
        touch "$out"
      '';
  python-lint =
    let
      echoPython = pkgs.python3.withPackages (ps: [ ps.requests ]);
      echoTarget = "py" + lib.replaceStrings [ "." ] [ "" ] pkgs.python3.pythonVersion;
      sources = lib.fileset.toSource {
        root = ../.;
        fileset = lib.fileset.unions [
          ../ruff.toml
          ../ty.toml
          (lib.fileset.fileFilter (file: file.hasExt "py") ../.)
        ];
      };
    in
    pkgs.runCommand "erm-python-lint"
      {
        nativeBuildInputs = [
          pkgs.ruff
          pkgs.ty
        ];
      }
      ''
        cd ${sources}
        # Run every tool, so one build reports every problem.
        status=0
        ruff check --no-cache . || status=1
        ruff format --no-cache --check . || status=1
        ty check --error-on-warning || status=1
        ty check --error-on-warning --python ${echoPython} \
          --python-version ${pkgs.python3.pythonVersion} tests/integration/echo.py || status=1
        grep -qF '"tests/integration/echo.py" = "${echoTarget}"' ruff.toml || {
          echo "ruff.toml must target ${echoTarget} for echo.py, like the NixOS VM's Python"
          status=1
        }
        [ "$status" = 0 ]
        touch "$out"
      '';
}
// lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  process-integration =
    pkgs.runCommand "erm-process-integration"
      {
        nativeBuildInputs = [ pkgs.python315 ];
        ERM_BINARY = lib.getExe erm;
        SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
      }
      ''
        python3 -B -m unittest discover -v -s ${../tests/integration}
        touch "$out"
      '';
  integration = integrationTest;
  integration-static = integrationTestStatic;
}

{ pkgs, sourcesOf }:
let
  inherit (pkgs) lib python3;
  echoPython = python3.withPackages (ps: [ ps.requests ]);
  echoTarget = "py" + lib.replaceStrings [ "." ] [ "" ] python3.pythonVersion;
in
pkgs.runCommand "erm-ty" { nativeBuildInputs = [ pkgs.ty ]; } ''
  cd ${sourcesOf "py"}
  # Run every check, so one build reports every problem.
  status=0
  ty check --error-on-warning || status=1
  ty check --error-on-warning --python ${echoPython} \
    --python-version ${python3.pythonVersion} tests/integration/echo.py || status=1
  grep -qF '"tests/integration/echo.py" = "${echoTarget}"' ruff.toml || {
    echo "ruff.toml must target ${echoTarget} for echo.py, like the NixOS VM's Python"
    status=1
  }
  [ "$status" = 0 ]
  touch "$out"
''

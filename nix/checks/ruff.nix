{ pkgs, sourcesOf }:
pkgs.runCommand "erm-ruff" { nativeBuildInputs = [ pkgs.ruff ]; } ''
  cd ${sourcesOf "py"}
  # Run both, so one build reports every problem.
  status=0
  ruff check --no-cache . || status=1
  ruff format --no-cache --check . || status=1
  [ "$status" = 0 ]
  touch "$out"
''

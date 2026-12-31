{ pkgs }:
pkgs.runCommand "erm-actionlint" { nativeBuildInputs = [ pkgs.actionlint ]; } ''
  cp -r ${../../.github} .github
  # Enable project discovery and validation of local composite actions.
  mkdir .git
  actionlint
  touch "$out"
''

{ pkgs, root }:
pkgs.runCommand "erm-tix" { nativeBuildInputs = [ pkgs.tix ]; } ''
  cd ${root}
  bash scripts/check-tix.sh
  touch "$out"
''

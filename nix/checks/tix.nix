{ pkgs, root }:
pkgs.runCommand "erm-tix" { nativeBuildInputs = [ pkgs.tix ]; } ''
  cd ${root}
  tix check
  touch "$out"
''

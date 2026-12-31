{ pkgs, sourcesOf }:
pkgs.runCommand "erm-shfmt" { nativeBuildInputs = [ pkgs.shfmt ]; } ''
  shfmt --diff ${sourcesOf "sh"}
  touch "$out"
''

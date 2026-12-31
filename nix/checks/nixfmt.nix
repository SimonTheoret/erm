{ pkgs }:
pkgs.runCommand "erm-nixfmt" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
  find ${../..} -name '*.nix' -exec nixfmt --check {} +
  touch "$out"
''

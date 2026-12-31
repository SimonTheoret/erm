{ pkgs, root }:
pkgs.runCommand "erm-nixfmt" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
  find ${root} -name '*.nix' -exec nixfmt --check {} +
  touch "$out"
''

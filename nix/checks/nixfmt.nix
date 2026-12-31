{ pkgs, sourcesOf }:
pkgs.runCommand "erm-nixfmt" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
  find ${sourcesOf "nix"} -name '*.nix' -exec nixfmt --check {} +
  touch "$out"
''

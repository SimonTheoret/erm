{ pkgs, root }:
pkgs.runCommand "erm-shfmt" { nativeBuildInputs = [ pkgs.shfmt ]; } ''
  # shfmt also finds scripts by their shebang, so it needs every file.
  shfmt --diff ${root}
  touch "$out"
''

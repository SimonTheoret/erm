{ pkgs, root }:
pkgs.runCommand "erm-actionlint" { nativeBuildInputs = [ pkgs.actionlint ]; } ''
  ln -s ${root + "/.github"} .github
  mkdir .git
  actionlint
  touch "$out"
''

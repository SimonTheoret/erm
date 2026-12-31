{ pkgs, erm }:
pkgs.runCommand "erm-process-integration"
  {
    nativeBuildInputs = [ pkgs.python315 ];
    ERM_BINARY = pkgs.lib.getExe erm;
    SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
  }
  ''
    python3 -B -m unittest discover -v -s ${../../tests/integration}
    touch "$out"
  ''

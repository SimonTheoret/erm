{
  pkgs,
  name,
  version,
  ermStatic,
}:
let
  healthcheckBusyBox =
    (pkgs.pkgsStatic.busybox.override {
      enableMinimal = true;
      enableAppletSymlinks = false;
      extraConfig = ''
        CONFIG_BUSYBOX y
        CONFIG_SH_IS_ASH n
        CONFIG_SH_IS_NONE y
        CONFIG_WGET y
      '';
    }).overrideAttrs
      {
        postInstall = "";
        separateDebugInfo = false;
        stripAllList = [ "bin" ];
      };
in
pkgs.pkgsStatic.dockerTools.buildLayeredImage {
  name = "${name}";
  tag = "${version}";
  contents = [
    pkgs.dockerTools.caCertificates
    ermStatic
  ];

  config = {
    Entrypoint = [
      "${pkgs.lib.getExe ermStatic}"
    ];
    # A single-applet BusyBox executable runs wget directly.
    Healthcheck.Test = [
      "CMD"
      (pkgs.lib.getExe healthcheckBusyBox)
      "-q"
      "-Y"
      "off"
      "-O"
      "/dev/null"
      "http://127.0.0.1:4321/__health"
    ];
    # Docker stores health check durations in nanoseconds.
    Healthcheck.StartPeriod = 30 * 1000000000;
    Healthcheck.StartInterval = 1000000000;
    Healthcheck.Interval = 5 * 1000000000;
  };
}

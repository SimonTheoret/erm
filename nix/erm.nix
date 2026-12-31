{
  pkgs,
  crane,
  toolchains,
  features ? [ "json" ],
  # Package set of the platform ERM runs on, e.g. pkgs.pkgsStatic.
  targetPkgs ? pkgs,
  auditable ? true,
  noDefaultFeature ? false,
}:
let
  craneLib = (crane.mkLib targetPkgs).overrideToolchain (toolchains.release targetPkgs);

  metadata = craneLib.crateNameFromCargoToml { cargoToml = ../Cargo.toml; };
  name = metadata.pname;
  version = metadata.version;

  commonArgs = {
    meta = {
      license = pkgs.lib.licenses.mit;
      mainProgram = name;
      maintainers = [ "simon.theoret99@gmail.com" ];
    };

    # cleanCargoSource keeps every TOML file, so editing ruff.toml or supply-chain/ would rebuild ERM.
    src = pkgs.lib.fileset.toSource {
      root = ../.;
      fileset = pkgs.lib.fileset.unions [
        (craneLib.fileset.cargoTomlAndLock ../.)
        (pkgs.lib.fileset.maybeMissing ../.cargo)
        (craneLib.fileset.rust ../.)
      ];
    };
    strictDeps = true;
    cargoBuildExtraArgs =
      pkgs.lib.optionalString (features != [ ]) ("--features " + (pkgs.lib.strings.join "," features))
      + pkgs.lib.optionalString noDefaultFeature " --no-default-features";
  };

  # Only the artifact selected below is evaluated and built.
  cargoArtifacts = craneLib.buildDepsOnly (
    commonArgs
    // {
      # Crane also runs `cargo check` here, but most of its output is useless to `cargo build`.
      cargoCheckCommand = "true";
    }
  );
in
{
  erm = craneLib.buildPackage (
    {
      inherit cargoArtifacts;
      doCheck = true;
      nativeCheckInputs = [ pkgs.cacert ];
      postInstall = pkgs.lib.optionalString targetPkgs.stdenv.hostPlatform.isLinux ''
        ${pkgs.binutils}/bin/strip --strip-unneeded "$out/bin/${name}"
      '';
      installCheckPhase = ''
        runHook preInstallCheck
        test "$("$out/bin/${name}" --version)" = "${name} ${version}"
        runHook postInstallCheck
      '';
    }
    // commonArgs
    // pkgs.lib.optionalAttrs auditable {
      nativeBuildInputs = [ pkgs.cargo-auditable ];
      cargoBuildCommand = ''cargo auditable build --profile "$CARGO_PROFILE"'';
    }
  );
}

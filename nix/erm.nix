{
  pkgs,
  crane,
  toolchains,
  features ? [ "json" ],
  static ? false,
  auditable ? true,
  noDefaultFeature ? false,
  macosWithoutNix ? false,
}:
let
  oldestMacosVersion = "11.0";
  buildPkgs = if static then pkgs.pkgsStatic else pkgs;
  craneLib = (crane.mkLib buildPkgs).overrideToolchain (toolchains.release buildPkgs);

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
  }
  // pkgs.lib.optionalAttrs macosWithoutNix {
    RUSTFLAGS = "-C link-arg=-Wl,-dead_strip_dylibs";
    postPatch = "export MACOSX_DEPLOYMENT_TARGET=${oldestMacosVersion}";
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
      postInstall = pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
        ${pkgs.binutils}/bin/strip --strip-unneeded "$out/bin/${name}"
      '';
      doInstallCheck = true;
      installCheckPhase = ''
        runHook preInstallCheck
        actual=$("$out/bin/${name}" --version)
        test "$actual" = "${name} ${version}"
      ''
      + pkgs.lib.optionalString macosWithoutNix ''
        PATH=${pkgs.llvm}/bin:$PATH bash ${../scripts/check-macos-binary.sh} \
          "$out/bin/${name}" ${oldestMacosVersion}
      ''
      + ''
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

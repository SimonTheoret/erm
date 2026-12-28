{
  pkgs,
  crane,
  features ? [ "json" ],
  static ? false,
  auditable ? true,
  noDefaultFeature ? false,
}:
let
  devToolchain = (fromTOML (builtins.readFile ../rust-toolchain.toml)).toolchain;
  # The build needs only cargo and rustc, not the components and targets developers use.
  toolchain =
    p:
    p.rust-bin.fromRustupToolchain {
      inherit (devToolchain) channel profile;
      targets = pkgs.lib.optional static pkgs.pkgsStatic.stdenv.hostPlatform.rust.rustcTarget;
    };
  craneLibDynamic = (crane.mkLib pkgs).overrideToolchain toolchain;
  craneLibStatic = (crane.mkLib pkgs.pkgsStatic).overrideToolchain toolchain;
  craneLib = if static then craneLibStatic else craneLibDynamic;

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
    # Only the test binaries skip fat LTO: the installed binary comes from the earlier buildPhase.
    # erm-deps needs the same setting, or the tests would recompile every dependency.
    preCheck = "export CARGO_PROFILE_RELEASE_LTO=false";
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
      postInstall = pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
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

{
  pkgs,
  crane,
  toolchains,
  features ? [ "json" ],
  # Package set of the platform ERM runs on, e.g. pkgs.pkgsStatic or one of pkgs.pkgsCross.
  targetPkgs ? pkgs,
  auditable ? true,
  noDefaultFeature ? false,
}:
let
  craneLib = (crane.mkLib targetPkgs).overrideToolchain (toolchains.release targetPkgs);

  inherit (targetPkgs.stdenv.hostPlatform) isWindows;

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
  // pkgs.lib.optionalAttrs isWindows {
    # aws-lc-sys includes sched.h, which winpthreads provides.
    buildInputs = [ targetPkgs.windows.pthreads ];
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
    // pkgs.lib.optionalAttrs isWindows {
      # Windows provides these DLLs. Users would lack any other.
      postFixup = ''
        imports=$($OBJDUMP -p "$out/bin/${name}.exe" | sed -n 's/^.*DLL Name: //p')
        test -n "$imports"
        systemDlls='(advapi32|bcryptprimitives|crypt32|kernel32|msvcrt|ntdll|oleaut32|ws2_32|api-ms-win-.*)\.dll'
        if grep -vixE "$systemDlls" <<< "$imports"; then
          echo "${name}.exe needs the DLLs above, which Windows may lack." >&2
          exit 1
        fi
      '';
    }
    // pkgs.lib.optionalAttrs auditable {
      nativeBuildInputs = [ pkgs.cargo-auditable ];
      cargoBuildCommand = ''cargo auditable build --profile "$CARGO_PROFILE"'';
    }
  );
}

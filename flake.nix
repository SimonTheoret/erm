{
  description = "A full flake for developping ERM.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
    crane.url = "github:ipetkov/crane/v0.24.0";
  };

  outputs =
    {
      nixpkgs,
      rust-overlay,
      flake-utils,
      crane,
      ...
    }:
    flake-utils.lib.eachSystem
      [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ]
      (
        system:
        let
          manifest = builtins.fromTOML (builtins.readFile ./Cargo.toml);
          inherit (manifest.package) name version;
          overlays = [ (import rust-overlay) ];
          pkgs = import nixpkgs { inherit system overlays; };
          toolchains = import ./nix/toolchains.nix { inherit (pkgs) lib; };
          package = args: (import ./nix/erm.nix ({ inherit pkgs crane toolchains; } // args)).erm;
          erm = package { };
          ermStatic = package { targetPkgs = pkgs.pkgsStatic; };
          integrationTest = import ./tests/integration {
            inherit pkgs;
            erm = erm;
          };
          integrationTestStatic = import ./tests/integration {
            inherit pkgs;
            erm = ermStatic;
          };
        in
        {
          packages = {
            default = erm;
            static = ermStatic;
            slim = package { features = [ ]; };
            slimStatic = package {
              features = [ ];
              targetPkgs = pkgs.pkgsStatic;
            };
          }
          // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            dockerImage = import ./nix/docker.nix {
              inherit
                pkgs
                name
                version
                ermStatic
                ;
            };
          }
          // pkgs.lib.optionalAttrs (system == "x86_64-linux") {
            windows-x86_64 = package { targetPkgs = pkgs.pkgsCross.mingwW64; };
            windows-aarch64 = package { targetPkgs = import ./nix/windows-aarch64.nix { inherit pkgs; }; };
          };
          formatter = pkgs.nixfmt;
          devShells = import ./nix/dev-shells.nix { inherit pkgs toolchains; };
          checks = import ./nix/checks {
            inherit
              pkgs
              crane
              toolchains
              erm
              integrationTest
              integrationTestStatic
              ;
          };

          apps = pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            integration-explore = {
              type = "app";
              program =
                let
                  test = import ./tests/integration {
                    inherit pkgs;
                    erm = erm;
                    explore = true;
                  };
                in
                "${test.driverInteractive}/bin/nixos-test-driver";
            };
            integration-static-explore = {
              type = "app";
              program =
                let
                  test = import ./tests/integration {
                    inherit pkgs;
                    erm = ermStatic;
                    explore = true;
                  };
                in
                "${test.driverInteractive}/bin/nixos-test-driver";
            };
            integration = {
              type = "app";
              program = "${integrationTest.driverInteractive}/bin/nixos-test-driver";
            };
          };
        }
      );
}

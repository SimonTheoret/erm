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
          # The pinned compiler without the editor components and musl targets.
          rustCi = pkgs.rust-bin.fromRustupToolchain {
            inherit ((builtins.fromTOML (builtins.readFile ./rust-toolchain.toml)).toolchain) channel;
            profile = "minimal";
            components = [
              "clippy"
              "rustfmt"
            ];
          };
          package = args: (import ./nix/erm.nix ({ inherit pkgs crane; } // args)).erm;
          erm = package { };
          ermStatic = package { static = true; };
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
              static = true;
            };
            dockerImage = import ./nix/docker.nix {
              inherit
                pkgs
                name
                version
                ermStatic
                ;
            };
          };
          formatter = pkgs.nixfmt;
          devShells = import ./nix/devshells.nix { inherit pkgs rustCi; };
          checks = import ./nix/checks.nix {
            inherit
              pkgs
              crane
              rustCi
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

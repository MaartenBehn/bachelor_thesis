{
  description = "Bachelor thesis website and NixOS module";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
    in {
      packages = forAllSystems (pkgs: rec {
        default = bachelor-thesis;
        bachelor-thesis = pkgs.callPackage ./nix/package.nix { };
        website = bachelor-thesis;
      });

      nixosModules = {
        default = ./nix/bachelor-thesis.nix;
        bachelor-thesis = ./nix/bachelor-thesis.nix;
      };
    };
}

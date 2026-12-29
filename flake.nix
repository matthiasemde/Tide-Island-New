{
  description = "Tide Island for Wayland";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    package = pkgs.callPackage ./nix/package.nix {};
    module = import ./nix/home-manager.nix {inherit package;};
    preview = pkgs.callPackage ./nix/preview.nix {inherit package;};
  in {
    packages.${system} = {
      default = package;
      tide-island-new = package;
    };
    apps.${system} = {
      default = {
        type = "app";
        program = pkgs.lib.getExe package;
      };
      test-x11 = {
        type = "app";
        program = pkgs.lib.getExe preview;
      };
    };
    homeManagerModules = {
      default = module;
      tide-island-new = module;
    };
    checks.${system} = import ./nix/checks.nix {
      inherit pkgs package module home-manager preview;
    };
  };
}

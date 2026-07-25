{
  description = "Fuleco Shell - Hyprland and Quickshell desktop environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
  };

  outputs =
    {
      self,
      nixpkgs,
      hyprland,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = self.packages.${system}.fuleco-shell;
          fuleco-shell = pkgs.callPackage ./nix/package.nix { };
          fuleco-icon-theme =
            pkgs.callPackage (./. + "/Marathon Shell icon library/icons") {
              breezeIcons = pkgs.kdePackages.breeze-icons;
            };
        }
      );

      nixosModules = {
        default = self.nixosModules.fuleco-shell;
        fuleco-shell =
          { lib, pkgs, ... }:
          let
            system = pkgs.stdenv.hostPlatform.system;
          in
          {
            imports = [ ./nix/nixos-module.nix ];

            programs.fuleco-shell = {
              hyprlandPackage = lib.mkDefault hyprland.packages.${system}.hyprland;
              portalPackage = lib.mkDefault hyprland.packages.${system}.xdg-desktop-portal-hyprland;
            };
          };
      };

      homeManagerModules = {
        default = self.homeManagerModules.fuleco-shell;
        fuleco-shell = import ./nix/home-manager-module.nix;
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}

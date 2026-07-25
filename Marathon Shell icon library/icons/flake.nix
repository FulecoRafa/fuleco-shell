{
  description = "Fuleco Shell icon theme";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
    in {
      packages = forAll (pkgs: {
        default = pkgs.callPackage ./default.nix {
          breezeIcons = pkgs.kdePackages.breeze-icons;
        };
        fuleco-icon-theme = self.packages.${pkgs.system}.default;
      });

      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = [ pkgs.librsvg pkgs.gtk3 pkgs.libxml2 ];
        };
      });
    };
}

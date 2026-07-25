{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.fuleco-shell;
  defaultPackage = pkgs.callPackage ./package.nix { };
  defaultIconPackage =
    pkgs.callPackage (../. + "/Marathon Shell icon library/icons") {
      breezeIcons = pkgs.kdePackages.breeze-icons;
    };
in
{
  options.programs.fuleco-shell = {
    enable = lib.mkEnableOption "the Fuleco Shell desktop environment";

    package = lib.mkOption {
      type = lib.types.package;
      default = defaultPackage;
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "Fuleco Shell package to install.";
    };

    iconPackage = lib.mkOption {
      type = lib.types.package;
      default = defaultIconPackage;
      defaultText = lib.literalExpression
        ''pkgs.callPackage (../. + "/Marathon Shell icon library/icons") { breezeIcons = pkgs.kdePackages.breeze-icons; }'';
      description = "Fuleco icon theme package installed system-wide.";
    };

    hyprlandPackage = lib.mkOption {
      type = lib.types.package;
      default = pkgs.hyprland;
      defaultText = lib.literalExpression "pkgs.hyprland";
      description = "Hyprland package used to run Fuleco Shell.";
    };

    portalPackage = lib.mkOption {
      type = lib.types.package;
      default = pkgs.xdg-desktop-portal-hyprland;
      defaultText = lib.literalExpression "pkgs.xdg-desktop-portal-hyprland";
      description = "XDG desktop portal built for the selected Hyprland version.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.hyprland = {
      enable = true;
      package = cfg.hyprlandPackage;
      portalPackage = cfg.portalPackage;
      xwayland.enable = true;
    };
    programs.dconf.enable = true;

    security.polkit.enable = true;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    services.upower.enable = true;

    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    };

    environment.systemPackages = [
      cfg.package
      cfg.iconPackage
    ];

    environment.sessionVariables = {
      GTK_THEME = "Adwaita:dark";
      QS_ICON_THEME = "Fuleco";
      QT_ICON_THEME = "Fuleco";
      QT_QPA_PLATFORM = "wayland";
      QT_QPA_PLATFORMTHEME = "kde";
      QT_STYLE_OVERRIDE = "Breeze";
      XCURSOR_THEME = "breeze_cursors";
      XCURSOR_SIZE = "24";
      XDG_CURRENT_DESKTOP = "Hyprland";
      XDG_SESSION_DESKTOP = "Hyprland";
      XDG_SESSION_TYPE = "wayland";
    };

    fonts.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-color-emoji
      (google-fonts.override {
        fonts = [
          "Oswald"
          "VT323"
        ];
      })
    ];
  };
}

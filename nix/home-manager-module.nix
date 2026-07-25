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
  share = "${cfg.package}/share/fuleco-shell";
in
{
  options.programs.fuleco-shell = {
    enable = lib.mkEnableOption "the Fuleco Shell user configuration";

    package = lib.mkOption {
      type = lib.types.package;
      default = defaultPackage;
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "Fuleco Shell package containing the configuration files.";
    };

    iconPackage = lib.mkOption {
      type = lib.types.package;
      default = defaultIconPackage;
      defaultText = lib.literalExpression
        ''pkgs.callPackage (../. + "/Marathon Shell icon library/icons") { breezeIcons = pkgs.kdePackages.breeze-icons; }'';
      description = "Fuleco icon theme package used by GTK, Qt/KDE and Quickshell.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages =
      with pkgs;
      [
        cfg.package
        cfg.iconPackage
        quickshell
        ghostty
        kdePackages.dolphin
        kdePackages.breeze
        kdePackages.breeze-icons
        kdePackages.plasma-integration
        qt6Packages.qt6ct
        fuzzel
        hypridle
        hyprlock
        hyprpaper
        playerctl
        brightnessctl
        btop
        grim
        slurp
        wl-clipboard
        libnotify
        wayvnc
        nushell
        git
        helix
        jujutsu
      ]
      ++ lib.optional (pkgs ? gradia) pkgs.gradia;

    xdg.configFile = {
      "hypr/hyprland.lua".source = "${share}/dotfiles/hypr/hyprland.lua";
      "hypr/binds.lua".source = "${share}/dotfiles/hypr/binds.lua";
      "hypr/rules.lua".source = "${share}/dotfiles/hypr/rules.lua";
      "hypr/colors.lua".source = "${share}/themes/hypr/colors.lua";
      "hypr/hypridle.conf".source = "${share}/dotfiles/hypr/hypridle.conf";
      "quickshell" = {
        source = "${share}/dotfiles/quickshell";
        recursive = true;
      };
      "ghostty/config".source = "${share}/themes/apps/ghostty/config";
      "dolphinrc".source = "${share}/themes/apps/dolphin/dolphinrc";
      "fuzzel/fuzzel.ini".source = "${share}/themes/apps/fuzzel/fuzzel.ini";
      "kdeglobals".source = "${share}/themes/apps/kde/kdeglobals";
      "qt6ct/fuleco.qss".source = "${share}/themes/qt/fuleco.qss";
      "qt6ct/colors/fuleco.conf".source = "${share}/themes/qt/fuleco.conf";
      "gtk-3.0/gtk.css".source = "${share}/themes/gtk/gtk.css";
      "gtk-3.0/settings.ini".source = "${share}/themes/gtk/settings.ini";
      "gtk-4.0/gtk.css".source = "${share}/themes/gtk/gtk.css";
      "gtk-4.0/settings.ini".source = "${share}/themes/gtk/settings.ini";
      "qt6ct/qt6ct.conf".text = ''
        [Appearance]
        color_scheme_path=${config.xdg.configHome}/qt6ct/colors/fuleco.conf
        custom_palette=true
        icon_theme=Fuleco
        standard_dialogs=default
        style=Breeze

        [Fonts]
        fixed="JetBrains Mono,10,-1,5,50,0,0,0,0,0"
        general="Oswald,11,-1,5,50,0,0,0,0,0"

        [Interface]
        activate_item_on_single_click=0
        buttonbox_layout=0
        dialog_buttons_have_icons=1
        menus_have_icons=true
        show_shortcuts_in_context_menus=true
        stylesheets=${config.xdg.configHome}/qt6ct/fuleco.qss
        toolbutton_style=4
        underline_shortcut=1
        wheel_scroll_lines=3
      '';
    };

    # KDE Frameworks applications (including Dolphin's file view) resolve the
    # name from kdeglobals through the color-schemes data directory.  Without
    # this file, KColorScheme silently falls back to its light default palette.
    xdg.dataFile."color-schemes/Fuleco.colors".source =
      "${share}/themes/apps/kde/kdeglobals";

    dconf.settings."org/gnome/desktop/interface"."icon-theme" = "Fuleco";

    home.sessionVariables = {
      GTK_THEME = "Adwaita:dark";
      QS_ICON_THEME = "Fuleco";
      QT_ICON_THEME = "Fuleco";
      XCURSOR_THEME = "breeze_cursors";
      XCURSOR_SIZE = "24";
      QT_QPA_PLATFORMTHEME = "kde";
      QT_STYLE_OVERRIDE = "Breeze";
    };
  };
}

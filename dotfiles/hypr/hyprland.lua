-- fuleco-shell — Hyprland configuration
-- https://wiki.hypr.land/Configuring/Start/
-- Split into multiple files via require():
--   require("binds")      keybindings
--   require("rules")      window / layer rules
-- Colors sourced from themes/hypr/colors.lua (symlinked alongside this file)

local c = require("colors")

------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "Virtual-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1,
})

-- Fallback for physical machines and other hypervisors.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP XDG_SESSION_TYPE QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME QT_STYLE_OVERRIDE QT_ICON_THEME GTK_THEME XCURSOR_THEME XCURSOR_SIZE QS_ICON_THEME")
    hl.exec_cmd("quickshell -p ~/.config/quickshell/shell.qml")
    hl.exec_cmd("hypridle")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE",    "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME",   "breeze_cursors")
hl.env("QS_ICON_THEME",   "Fuleco")
hl.env("QT_ICON_THEME",   "Fuleco")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("QT_STYLE_OVERRIDE", "Breeze")
hl.env("GTK_THEME", "Adwaita:dark")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 2,
        col = {
            active_border   = { colors = { c.accent, c.accent2 }, angle = 45 },
            inactive_border = c.surface0,
        },
        resize_on_border = true,
        layout = "dwindle",
    },

    decoration = {
        rounding       = 8,
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 0.95,
        shadow = {
            enabled      = true,
            range        = 12,
            render_power = 3,
            color        = 0xcc000000,
        },
        blur = {
            enabled         = true,
            size            = 6,
            passes          = 2,
            new_optimizations = true,
            xray            = false,
        },
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },

    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        sensitivity  = 0,
        touchpad = {
            natural_scroll    = true,
            disable_while_typing = true,
        },
    },

    dwindle = {
        preserve_split = true,
        smart_split    = false,
    },
})

--------------------
---- ANIMATIONS ----
--------------------

hl.curve("smooth", {
    type = "bezier",
    points = { { 0.05, 0.9 }, { 0.1, 1.05 } },
})
hl.curve("almostLinear", {
    type = "bezier",
    points = { { 0.5, 1 }, { 0.6, 1 } },
})
hl.curve("quick", {
    type = "bezier",
    points = { { 0.15, 0 }, { 0.1, 1 } },
})

hl.animation({ leaf = "global",        enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "windows",       enabled = true, speed = 5,    bezier = "smooth" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4,    bezier = "smooth",       style = "slide" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 4,    bezier = "almostLinear", style = "popin 80%" })
hl.animation({ leaf = "fade",          enabled = true, speed = 5,    bezier = "almostLinear" })
hl.animation({ leaf = "layers",        enabled = true, speed = 4,    bezier = "smooth" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 3,    bezier = "smooth",       style = "slide" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 3,    bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 5,    bezier = "smooth",       style = "slidevert" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 4,    bezier = "smooth",       style = "slidevert" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 4,    bezier = "almostLinear", style = "slidevert" })

---------------------
---- KEYBINDINGS ----
---------------------

require("binds")

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

require("rules")

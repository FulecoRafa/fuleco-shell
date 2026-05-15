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
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("quickshell -c fuleco")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE",    "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland")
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

hl.bezier("smooth",       0.05, 0.9,  0.1,  1.05)
hl.bezier("almostLinear", 0.5,  1,    0.6,  1)
hl.bezier("quick",        0.15, 0,    0.1,  1)

hl.animation({ leaf = "global",        enabled = true })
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

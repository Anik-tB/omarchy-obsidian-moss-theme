-- Obsidian Moss look: tight gaps, quick animations, and glass blur behind the
-- shell's drawers, menus and notifications. Loaded last from hyprland.lua.

hl.config({
    general = { gaps_in = 2, gaps_out = 4, border_size = 2, resize_on_border = true },
    decoration = {
        shadow = { enabled = false },
        blur = {
            enabled = true,
            size = 9,
            passes = 3,
            new_optimizations = true,
            xray = false,
            contrast = 1.02,
            brightness = 0.64, -- holds white windows back so light text stays readable
            noise = 0.015,
            vibrancy = 0.54,
            vibrancy_darkness = 0.25,
            popups = true,
        },
    },
})

-- Quick start, smooth finish
hl.curve("easeOutQuint", {
    type = "bezier",
    points = { { 0.22, 1.00 }, { 0.36, 1.00 } },
})

-- Smooth fades
hl.curve("smoothFade", {
    type = "bezier",
    points = { { 0.25, 0.10 }, { 0.25, 1.00 } },
})

-- Linear curve for quick closing
hl.curve("linear", {
    type = "bezier",
    points = { { 0.00, 0.00 }, { 1.00, 1.00 } },
})

-- Window animations
hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 3,
    bezier = "easeOutQuint",
    style = "popin 90%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 1.5,
    bezier = "linear",
    style = "popin 90%",
})

hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 3,
    bezier = "easeOutQuint",
})

-- Fades and focus changes
hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 2,
    bezier = "smoothFade",
})

hl.animation({
    leaf = "fadeIn",
    enabled = true,
    speed = 1.5,
    bezier = "smoothFade",
})

hl.animation({
    leaf = "fadeOut",
    enabled = true,
    speed = 1.2,
    bezier = "linear",
})

hl.animation({
    leaf = "fadeDim",
    enabled = true,
    speed = 2,
    bezier = "smoothFade",
})

-- Launcher and popup layers
hl.animation({
    leaf = "layersIn",
    enabled = true,
    speed = 2.5,
    bezier = "easeOutQuint",
    style = "fade",
})

hl.animation({
    leaf = "layersOut",
    enabled = true,
    speed = 1.2,
    bezier = "linear",
    style = "fade",
})

hl.animation({
    leaf = "fadeLayersIn",
    enabled = true,
    speed = 1.5,
    bezier = "smoothFade",
})

hl.animation({
    leaf = "fadeLayersOut",
    enabled = true,
    speed = 1.2,
    bezier = "linear",
})

-- Active border transition
hl.animation({
    leaf = "border",
    enabled = true,
    speed = 2,
    bezier = "smoothFade",
})

hl.animation({
    leaf = "borderangle",
    enabled = false,
})

-- Workspace transitions
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 3.5,
    bezier = "easeOutQuint",
    style = "slide",
})

hl.animation({
    leaf = "specialWorkspace",
    enabled = true,
    speed = 2.5,
    bezier = "easeOutQuint",
    style = "slidefadevert 12%",
})

-- Frosted-glass shell overlays: blur behind bar/popups/menus/notifications/OSD,
-- never behind normal application windows.
o.window(".*", { no_blur = true })
hl.layer_rule({ match = { namespace = "omarchy-bar" }, blur = true, ignore_alpha = 0.3 })
hl.layer_rule({ match = { namespace = "omarchy-notifications" }, blur = true, ignore_alpha = 0.2 })
-- Drawers blur the live windows behind them, and animate themselves. The bar
-- is fully transparent, so it needs no blur.
hl.layer_rule({ match = { namespace = "^anik-caelestia-shell$" }, blur = true, ignore_alpha = 0.3, no_anim = true })
for _, ns in ipairs({
  "omarchy-menu",
  "omarchy-clipboard",
  "omarchy-emojis",
  "omarchy-osd",
  "omarchy-polkit",
  "omarchy-reminders",
  "omarchy-keyboard-panel",
  "omarchy-network-qr",
}) do
  hl.layer_rule({ match = { namespace = "^" .. ns .. "$" }, blur = true, ignore_alpha = 0.15 })
end

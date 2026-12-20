------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1200@144",
    position = "0x0",
    scale    = "1.2",
})
-- Any other monitor: preferred resolution, placed automatically
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
-- Workspaces 1-10 are persistent and follow the connected monitor. They used to
-- be pinned to DP-1: with only the laptop screen (eDP-1) connected, Hyprland had
-- to give it workspace 11 at login, and windows opened there out of reach of
-- SUPER+[0-9]. Workspace 1 is the one the laptop starts on.
hl.workspace_rule({ workspace = "1", persistent = true, default = true })
for i = 2, 10 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

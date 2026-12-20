-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -n -d")  -- Quickshell bar (~/.config/quickshell)
    -- hl.exec_cmd("swaync")
    hl.exec_cmd("awww-daemon")
end)

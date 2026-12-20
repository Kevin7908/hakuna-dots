require("modules.monitors")
require("modules.binds")
require("modules.autostart")
require("modules.env")
require("modules.permissions")
require("modules.decorations")
require("modules.layout")
require("modules.misc")
require("modules.input")
require("modules.windowsrules")
require("modules.layers")

-- Machine-specific overrides (monitors, keyboard layout, ...). The file is
-- ignored by git: copy local.lua.example to local.lua and edit it.
local localConfig = os.getenv("HOME") .. "/.config/hypr/local.lua"
local file = io.open(localConfig, "r")
if file then
    file:close()
    dofile(localConfig)
end

-- Personal Hyprland configuration

local config_dir = os.getenv("HOME") .. "/.config/hypr"

package.path = config_dir .. "/?.lua;" ..
               config_dir .. "/?/init.lua;" ..
               package.path

-- Core
require("lua.environment")
require("lua.monitor")
require("lua.input")
require("lua.general")

-- Appearance
require("lua.decoration")
require("lua.animations")
require("lua.plugins")

-- Applications and keybindings
require("lua.keybindings")

-- Startup
require("lua.autostart")

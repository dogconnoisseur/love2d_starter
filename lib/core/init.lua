-- Optional shortcut: local core = require("lib.core"), then core.Timer, core.Camera, ...
-- Modules load only when first used, so this pulls in nothing you don't touch.
-- Each module also works on its own: require("lib.core.timer").

local path = ...

local files = {
	StateManager = "state_manager",
	Input = "input",
	Timer = "timer",
	Viewport = "viewport",
	Assets = "assets",
	Camera = "camera",
}

---@class Core
---@field StateManager StateManager
---@field Input Input
---@field Timer Timer
---@field Viewport Viewport
---@field Assets Assets
---@field Camera Camera
local core = setmetatable({}, {
	__index = function(self, name)
		local file = files[name]
		if file == nil then
			error("lib.core: no module named '" .. tostring(name) .. "'", 2)
		end
		local module = require(path .. "." .. file)
		rawset(self, name, module)
		return module
	end,
})

return core

-- Shared app context. The core objects are created by love.load in main.lua.
-- Require it from anywhere: local app = require("src.app")

---@class App
---@field width number game resolution width
---@field height number game resolution height
---@field scale_mode ViewportMode
---@field high_res boolean
---@field states StateManager
---@field input Input
---@field viewport Viewport
---@field assets Assets
---@field debug boolean
local app = {
	-- Base game resolution. Everything is drawn at this size and scaled to the window.
	-- In "expand" mode this is the minimum size: read the current one from
	-- app.viewport:get_dimensions().
	width = 640,
	height = 360,
	scale_mode = "expand", -- "integer" (crisp pixels), "fit" or "expand" (no borders)
	-- true: draw at the window's resolution (sharp text and shapes at any scale).
	-- false: draw at game resolution and scale up (pixel-art look; use a pixel font).
	high_res = true,

	debug = false,
}

return app

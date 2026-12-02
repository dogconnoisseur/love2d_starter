-- Game resolution, scaled to the window.
-- Standalone: no other modules needed. local Viewport = require("lib.core.viewport")
--
-- Everything between viewport:start() and viewport:finish() is drawn to a
-- canvas, which is then scaled to the window. Game code always draws in game
-- coordinates (e.g. 640x360).
--
-- high_res = true   the canvas has as many pixels as the scaled game area on
--                   screen, so text and shapes stay sharp at any scale. Load fonts
--                   with dpiscale = viewport.render_scale (Assets does this).
-- high_res = false  the canvas is exactly the game size and gets scaled up:
--                   the classic pixel-art look. Use a pixel font for sharp text.
--
-- Modes:
--   "integer"  scale by whole numbers only (crisp pixel art, may leave borders)
--   "fit"      scale as large as possible, keeping the aspect ratio (may leave borders)
--   "expand"   scale like "fit", then grow the game area to fill the window (no borders).
--              The game size is never smaller than the base size, but it changes
--              when the window does: always read it from get_dimensions().

---@alias ViewportMode "integer"|"fit"|"expand"

---@class Viewport
---@field base_width number size passed to new()
---@field base_height number
---@field width number current game size (differs from base in "expand" mode)
---@field height number
---@field mode ViewportMode
---@field canvas love.Canvas
---@field border_color number[]
---@field window_width number window size from the last resize()
---@field window_height number
---@field scale number game units -> window pixels
---@field high_res boolean
---@field render_scale number canvas pixels per game unit (scale if high_res, else 1)
---@field offset_x number
---@field offset_y number
local Viewport = {}

Viewport.__index = Viewport

---@return Viewport
---@param width number
---@param height number
---@param mode? ViewportMode
---@param high_res? boolean default true
function Viewport:new(width, height, mode, high_res)
	local instance = {}

	instance.base_width = width
	instance.base_height = height
	instance.width = width
	instance.height = height
	instance.mode = mode or "integer"
	instance.high_res = high_res ~= false
	instance.render_scale = 1
	instance.canvas = love.graphics.newCanvas(width, height)
	instance.border_color = { 0, 0, 0 }
	instance.scale = 1
	instance.offset_x = 0
	instance.offset_y = 0

	setmetatable(instance, self)
	instance:resize(love.graphics.getDimensions())
	return instance
end

-- Call from love.resize.
function Viewport:resize(window_width, window_height)
	if window_width <= 0 or window_height <= 0 then
		return -- minimized
	end
	self.window_width = window_width
	self.window_height = window_height

	local scale = math.min(window_width / self.base_width, window_height / self.base_height)
	if self.mode == "integer" then
		scale = math.max(1, math.floor(scale))
	end

	local width, height = self.base_width, self.base_height
	if self.mode == "expand" then
		width = math.ceil(window_width / scale)
		height = math.ceil(window_height / scale)
	end

	local render_scale = self.high_res and scale or 1

	if width ~= self.width or height ~= self.height or render_scale ~= self.render_scale then
		self.width = width
		self.height = height
		self.render_scale = render_scale
		self.canvas = love.graphics.newCanvas(width, height, { dpiscale = render_scale })
	end

	self.scale = scale
	self.offset_x = math.floor((window_width - width * scale) / 2)
	self.offset_y = math.floor((window_height - height * scale) / 2)
end

-- True if the window size changed without resize() being called.
---@return boolean
function Viewport:is_stale()
	local w, h = love.graphics.getDimensions()
	return w > 0 and h > 0 and (w ~= self.window_width or h ~= self.window_height)
end

---@return number width, number height
function Viewport:get_dimensions()
	return self.width, self.height
end

-- Window coordinates -> game coordinates.
---@return number x, number y
function Viewport:to_game(x, y)
	return (x - self.offset_x) / self.scale, (y - self.offset_y) / self.scale
end

-- Game coordinates -> window coordinates.
---@return number x, number y
function Viewport:to_window(x, y)
	return x * self.scale + self.offset_x, y * self.scale + self.offset_y
end

---@return number x, number y
function Viewport:get_mouse_position()
	return self:to_game(love.mouse.getPosition())
end

function Viewport:contains(x, y)
	return x >= 0 and y >= 0 and x < self.width and y < self.height
end

function Viewport:start()
	love.graphics.push("all")
	love.graphics.setCanvas(self.canvas)
	love.graphics.clear(0, 0, 0, 1)
end

function Viewport:finish()
	love.graphics.pop()

	love.graphics.push("all")
	love.graphics.clear(self.border_color)
	love.graphics.setColor(1, 1, 1)
	love.graphics.setBlendMode("alpha", "premultiplied")
	love.graphics.draw(self.canvas, self.offset_x, self.offset_y, 0, self.scale, self.scale)
	love.graphics.pop()
end

return Viewport

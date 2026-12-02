-- 2D camera: position, zoom, smooth follow, level bounds and screen shake.
-- Standalone: no other modules needed.
--
--   local Camera = require("lib.core.camera")
--   local camera = Camera:new()          -- optional: Camera:new(x, y, zoom)
--   camera:set_viewport(viewport)        -- optional, see below
--   camera:follow(player, 8)            -- target is any table with x, y
--   camera:set_bounds(0, 0, 1600, 1000) -- never show past the level edges
--   camera:shake(4, 0.3)                -- intensity (game units), duration
--   camera:update(dt)
--
--   camera:attach()
--   -- draw the world here, in world coordinates
--   camera:detach()
--   -- draw the HUD here, in game coordinates
--
-- camera.x, camera.y is the world point at the centre of the screen.
--
-- Screen size and mouse position come from the window. If you draw through a
-- scaled viewport, pass it to set_viewport(): any object with get_dimensions()
-- and get_mouse_position() works (lib/core/viewport.lua has both).

---@class Camera
---@field viewport? table anything with get_dimensions() and get_mouse_position()
---@field x number
---@field y number
---@field zoom number
---@field target? { x: number, y: number }
---@field smoothing number follow speed; 0 snaps to the target
---@field bounds? { x: number, y: number, width: number, height: number }
---@field shake_intensity number
---@field shake_duration number
---@field shake_time number
---@field shake_x number
---@field shake_y number
local Camera = {}

Camera.__index = Camera

---@param x? number
---@param y? number
---@param zoom? number
---@return Camera
function Camera:new(x, y, zoom)
	local instance = {}

	instance.viewport = nil
	instance.x = x or 0
	instance.y = y or 0
	instance.zoom = zoom or 1
	instance.target = nil
	instance.smoothing = 0
	instance.bounds = nil
	instance.shake_intensity = 0
	instance.shake_duration = 0
	instance.shake_time = 0
	instance.shake_x = 0
	instance.shake_y = 0

	setmetatable(instance, self)
	return instance
end

-- Use a scaled viewport's size and mouse position instead of the window's.
---@param viewport? table nil goes back to using the window
function Camera:set_viewport(viewport)
	self.viewport = viewport
end

-- Screen size the camera draws into.
---@return number width, number height
function Camera:get_screen_size()
	if self.viewport then
		return self.viewport:get_dimensions()
	end
	return love.graphics.getDimensions()
end

-- Follow a table with x and y fields. Higher smoothing = tighter; 0 = no smoothing.
---@param target? { x: number, y: number } nil stops following
---@param smoothing? number
function Camera:follow(target, smoothing)
	self.target = target
	self.smoothing = smoothing or 0
end

-- Jump straight to a position (still respects bounds).
---@param x number
---@param y number
function Camera:look_at(x, y)
	self.x, self.y = x, y
	self:clamp()
end

-- Limit the camera to a rectangle of the world.
---@param x number
---@param y number
---@param width number
---@param height number
function Camera:set_bounds(x, y, width, height)
	self.bounds = { x = x, y = y, width = width, height = height }
	self:clamp()
end

function Camera:clear_bounds()
	self.bounds = nil
end

-- Shake the view. A stronger shake replaces a weaker one already running.
---@param intensity number maximum offset, in game units
---@param duration number seconds
function Camera:shake(intensity, duration)
	if intensity >= self:current_shake() then
		self.shake_intensity = intensity
		self.shake_duration = duration
		self.shake_time = duration
	end
end

---@return number
function Camera:current_shake()
	if self.shake_time <= 0 or self.shake_duration <= 0 then
		return 0
	end
	return self.shake_intensity * (self.shake_time / self.shake_duration)
end

-- Size of the visible world area, in world units.
---@return number width, number height
function Camera:get_view_size()
	local w, h = self:get_screen_size()
	return w / self.zoom, h / self.zoom
end

-- Visible world rectangle: useful for only drawing what's on screen.
---@return number x, number y, number width, number height
function Camera:get_visible_area()
	local w, h = self:get_view_size()
	return self.x - w / 2, self.y - h / 2, w, h
end

-- Keep the view inside the bounds. If the level is smaller than the view, centre it.
function Camera:clamp()
	local b = self.bounds
	if b == nil then
		return
	end
	local w, h = self:get_view_size()

	if b.width <= w then
		self.x = b.x + b.width / 2
	else
		self.x = math.max(b.x + w / 2, math.min(b.x + b.width - w / 2, self.x))
	end
	if b.height <= h then
		self.y = b.y + b.height / 2
	else
		self.y = math.max(b.y + h / 2, math.min(b.y + b.height - h / 2, self.y))
	end
end

---@param dt number
function Camera:update(dt)
	if self.target then
		if self.smoothing > 0 then
			-- Frame-rate independent smoothing.
			local t = 1 - math.exp(-self.smoothing * dt)
			self.x = self.x + (self.target.x - self.x) * t
			self.y = self.y + (self.target.y - self.y) * t
		else
			self.x, self.y = self.target.x, self.target.y
		end
	end
	self:clamp()

	if self.shake_time > 0 then
		self.shake_time = math.max(0, self.shake_time - dt)
		local amount = self:current_shake()
		self.shake_x = (love.math.random() * 2 - 1) * amount
		self.shake_y = (love.math.random() * 2 - 1) * amount
	else
		self.shake_x, self.shake_y = 0, 0
	end
end

function Camera:attach()
	local w, h = self:get_screen_size()
	love.graphics.push()
	love.graphics.translate(w / 2, h / 2)
	love.graphics.scale(self.zoom)
	love.graphics.translate(-self.x + self.shake_x, -self.y + self.shake_y)
end

function Camera:detach()
	love.graphics.pop()
end

-- Game (screen) coordinates -> world coordinates.
---@return number x, number y
function Camera:to_world(x, y)
	local w, h = self:get_screen_size()
	return (x - w / 2) / self.zoom + self.x, (y - h / 2) / self.zoom + self.y
end

-- World coordinates -> game (screen) coordinates.
---@return number x, number y
function Camera:to_screen(x, y)
	local w, h = self:get_screen_size()
	return (x - self.x) * self.zoom + w / 2, (y - self.y) * self.zoom + h / 2
end

-- Mouse position in world coordinates.
---@return number x, number y
function Camera:get_mouse_position()
	if self.viewport then
		return self:to_world(self.viewport:get_mouse_position())
	end
	return self:to_world(love.mouse.getPosition())
end

return Camera

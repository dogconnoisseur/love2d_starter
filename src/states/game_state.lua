local core = require("lib.core")
local app = require("src.app")

local GameState = {}

function GameState:enter()
	local w, h = app.viewport:get_dimensions()

	self.timer = core.Timer:new()
	self.player = {
		x = w / 2,
		y = h / 2,
		size = 16,
		speed = 150,
		scale = 0,
	}
	self.seconds = 0
	self.fade = { alpha = 1 }

	-- Fade in from black, pop the player in, and count seconds survived.
	self.timer:tween(0.5, self.fade, { alpha = 0 }, "quad_out")
	self.timer:after(0.2, function()
		self.timer:tween(0.4, self.player, { scale = 1 }, "back_out")
	end)
	self.timer:every(1, function()
		self.seconds = self.seconds + 1
	end)
end

function GameState:update(dt)
	self.timer:update(dt)

	if app.input:pressed("pause") then
		app.states:push(require("src.states.pause_state"))
		return
	end

	local p = self.player
	local dx = app.input:axis("left", "right")
	local dy = app.input:axis("up", "down")

	-- Normalize so diagonal movement isn't faster.
	local len = math.sqrt(dx * dx + dy * dy)
	if len > 0 then
		dx, dy = dx / len, dy / len
	end

	local w, h = app.viewport:get_dimensions()
	local half = p.size / 2
	p.x = math.max(half, math.min(w - half, p.x + dx * p.speed * dt))
	p.y = math.max(half, math.min(h - half, p.y + dy * p.speed * dt))
end

function GameState:draw()
	local w, h = app.viewport:get_dimensions()

	love.graphics.clear(0.12, 0.14, 0.18)

	local p = self.player
	local size = p.size * p.scale
	love.graphics.setColor(0.95, 0.55, 0.3)
	love.graphics.rectangle("fill", p.x - size / 2, p.y - size / 2, size, size)

	love.graphics.setColor(1, 1, 1, 0.6)
	love.graphics.setFont(app.assets:font(10))
	love.graphics.print("Time: " .. self.seconds, 8, 8)
	love.graphics.print("WASD / arrows to move  ·  Esc to pause", 8, h - 18)

	if self.fade.alpha > 0 then
		love.graphics.setColor(0, 0, 0, self.fade.alpha)
		love.graphics.rectangle("fill", 0, 0, w, h)
	end
end

return GameState

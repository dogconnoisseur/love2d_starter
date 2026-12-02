local core = require("lib.core")
local app = require("src.app")

local MainMenuState = {}

function MainMenuState:enter()
	self.time = 0
	self.timer = core.Timer:new()

	-- Title drops in, then the prompt fades in.
	self.title = { offset = -120, alpha = 0 }
	self.prompt = { alpha = 0 }
	self.timer:tween(0.8, self.title, { offset = 0, alpha = 1 }, "back_out", function()
		self.timer:tween(0.4, self.prompt, { alpha = 1 })
	end)
end

function MainMenuState:update(dt)
	self.time = self.time + dt
	self.timer:update(dt)

	if app.input:pressed("confirm") or app.input:pressed("click") then
		app.states:switch(require("src.states.game_state"))
	elseif app.input:pressed("back") then
		love.event.quit()
	end
end

function MainMenuState:draw()
	local w, h = app.viewport:get_dimensions()

	love.graphics.clear(0.08, 0.08, 0.12)

	love.graphics.setColor(1, 1, 1, self.title.alpha)
	love.graphics.setFont(app.assets:font(32))
	love.graphics.printf("LÖVE Starter", 0, h * 0.28 + self.title.offset, w, "center")

	local blink = 0.5 + 0.5 * math.sin(self.time * 4)
	love.graphics.setColor(1, 1, 1, (0.4 + 0.6 * blink) * self.prompt.alpha)
	love.graphics.setFont(app.assets:font(16))
	love.graphics.printf("Press Enter to start", 0, h * 0.55, w, "center")

	love.graphics.setColor(1, 1, 1, 0.5)
	love.graphics.setFont(app.assets:font(10))
	love.graphics.printf("Esc quit  ·  F1 debug  ·  F5 restart  ·  F11 fullscreen", 0, h - 20, w, "center")
end

return MainMenuState

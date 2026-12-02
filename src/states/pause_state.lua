local app = require("src.app")

local PauseState = {
	transparent = true, -- draw the game underneath
}

function PauseState:update()
	if app.input:pressed("pause") or app.input:pressed("confirm") then
		app.states:pop()
	elseif app.input:pressed("quit") then
		app.states:pop()
		app.states:switch(require("src.states.main_menu_state"))
	end
end

function PauseState:draw()
	local w, h = app.viewport:get_dimensions()

	love.graphics.setColor(0, 0, 0, 0.6)
	love.graphics.rectangle("fill", 0, 0, w, h)

	love.graphics.setColor(1, 1, 1)
	love.graphics.setFont(app.assets:font(32))
	love.graphics.printf("Paused", 0, h * 0.33, w, "center")

	love.graphics.setFont(app.assets:font(16))
	love.graphics.printf("Esc / Enter to resume  ·  Q for main menu", 0, h * 0.55, w, "center")
end

return PauseState

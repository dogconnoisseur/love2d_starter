local core = require("lib.core")
local app = require("src.app")

-- LÖVE callbacks that get passed to input (if it handles them) and the current state.
-- Mouse callbacks and resize are defined below because they need the viewport.
local forwarded_callbacks = {
	"keypressed",
	"keyreleased",
	"textinput",
	"wheelmoved",
	"gamepadpressed",
	"gamepadreleased",
	"joystickadded",
	"joystickremoved",
	"focus",
}

local debug_font

local function forward(name, ...)
	if app.input[name] then
		app.input[name](app.input, ...)
	end
	app.states:emit(name, ...)
end

function love.load()
	love.graphics.setDefaultFilter("nearest", "nearest")

	app.viewport = core.Viewport:new(app.width, app.height, app.scale_mode, app.high_res)
	app.assets = core.Assets:new("assets")
	app.assets:set_font_scale(app.viewport.render_scale)
	debug_font = love.graphics.newFont(14)
	app.input = core.Input:new(require("src.bindings"))
	app.states = core.StateManager:new()

	love.graphics.setFont(app.assets:font(10))
	app.states:push(require("src.states.main_menu_state"))
end

function love.update(dt)
	-- Some window managers resize the window without sending a resize event.
	if app.viewport:is_stale() then
		love.resize(love.graphics.getDimensions())
	end

	app.states:update(dt)
	app.input:end_frame()
end

-- Drawn at window resolution, on top of the game.
local function draw_debug()
	local mx, my = app.viewport:get_mouse_position()
	local text = string.format(
		"FPS: %d\nMemory: %.1f KB\nStates: %d\nScale: %.2fx\nMouse: %d, %d",
		love.timer.getFPS(),
		collectgarbage("count"),
		#app.states.stack,
		app.viewport.scale,
		mx,
		my
	)
	love.graphics.setFont(debug_font)
	love.graphics.setColor(0, 0, 0, 0.6)
	love.graphics.rectangle("fill", 4, 4, 150, 92)
	love.graphics.setColor(1, 1, 1)
	love.graphics.print(text, 10, 8)
end

function love.draw()
	app.viewport:start()
	app.states:draw()
	app.viewport:finish()

	if app.debug then
		draw_debug()
	end
end

for _, name in ipairs(forwarded_callbacks) do
	love[name] = function(...)
		forward(name, ...)
	end
end

-- Mouse positions are converted to game coordinates before states see them.
function love.mousepressed(x, y, button, is_touch, presses)
	x, y = app.viewport:to_game(x, y)
	forward("mousepressed", x, y, button, is_touch, presses)
end

function love.mousereleased(x, y, button, is_touch, presses)
	x, y = app.viewport:to_game(x, y)
	forward("mousereleased", x, y, button, is_touch, presses)
end

function love.mousemoved(x, y, dx, dy, is_touch)
	x, y = app.viewport:to_game(x, y)
	local scale = app.viewport.scale
	forward("mousemoved", x, y, dx / scale, dy / scale, is_touch)
end

-- States get the new game size, not the window size.
function love.resize(w, h)
	app.viewport:resize(w, h)
	app.assets:set_font_scale(app.viewport.render_scale)
	forward("resize", app.viewport:get_dimensions())
end

-- Dev shortcuts: F1 debug overlay, F5 restart, F11 fullscreen.
function love.keypressed(key, scancode, is_repeat)
	if key == "f1" then
		app.debug = not app.debug
	elseif key == "f5" then
		love.event.quit("restart")
	elseif key == "f11" then
		love.window.setFullscreen(not love.window.getFullscreen())
		love.resize(love.graphics.getDimensions())
	end
	forward("keypressed", key, scancode, is_repeat)
end

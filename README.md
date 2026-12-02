# LÖVE Starter

A small library for [LÖVE](https://love2d.org) 11.5 games: state stack, action-based input,
resolution scaling, a camera, timers/tweens and cached asset loading. No external libraries.

Every file in `lib/core/` stands alone. None of them require another, so you can use just
the ones you want or copy one into a different project.

| Module | Require | What it does |
|---|---|---|
| State manager | `require("lib.core.state_manager")` | push / pop / switch a stack of game states |
| Input | `require("lib.core.input")` | named actions: down / pressed / released / axis |
| Timer | `require("lib.core.timer")` | after / every / tween, with easing |
| Viewport | `require("lib.core.viewport")` | fixed game resolution scaled to the window |
| Camera | `require("lib.core.camera")` | follow, zoom, level bounds, shake |
| Assets | `require("lib.core.assets")` | images, fonts, sounds and music, loaded once and cached |

`require("lib.core")` is a shortcut (`core.Timer`, `core.Camera`, ...) that only loads a
module the first time you use it.

## Example

A complete game using every module: a square you move around a level, with a following
camera, a tween, screen shake and a pause screen. Copy `lib/` into a new folder, add these
two files, and run `love .`.

`conf.lua`:

```lua
function love.conf(t)
	t.window.title = "My Game"
	t.window.width = 1280
	t.window.height = 720
	t.window.resizable = true
end
```

`main.lua`:

```lua
local StateManager = require("lib.core.state_manager")
local Input = require("lib.core.input")
local Timer = require("lib.core.timer")
local Viewport = require("lib.core.viewport")
local Assets = require("lib.core.assets")
local Camera = require("lib.core.camera")

local states, input, viewport, assets

-- States -------------------------------------------------------------------

local Game = {}
local Pause = { transparent = true } -- draw the game underneath

function Game:enter()
	self.player = { x = 0, y = 0, size = 0 }

	self.timer = Timer:new()
	self.timer:tween(0.4, self.player, { size = 16 }, "back_out")

	self.camera = Camera:new()
	self.camera:set_viewport(viewport)
	self.camera:follow(self.player, 8)
	self.camera:set_bounds(-400, -300, 800, 600)
end

function Game:update(dt)
	if input:pressed("pause") then
		states:push(Pause)
		return
	end
	if input:pressed("shake") then
		self.camera:shake(4, 0.3)
	end

	-- Move, staying inside the 800x600 level.
	local p = self.player
	p.x = math.max(-400, math.min(400, p.x + input:axis("left", "right") * 150 * dt))
	p.y = math.max(-300, math.min(300, p.y + input:axis("up", "down") * 150 * dt))

	self.timer:update(dt)
	self.camera:update(dt)
end

function Game:draw()
	love.graphics.clear(0.1, 0.1, 0.15)

	self.camera:attach() -- world coordinates
	love.graphics.setColor(1, 1, 1, 0.3)
	love.graphics.rectangle("line", -400, -300, 800, 600)
	love.graphics.setColor(1, 0.6, 0.3)
	local p = self.player
	love.graphics.rectangle("fill", p.x - p.size / 2, p.y - p.size / 2, p.size, p.size)
	self.camera:detach() -- back to screen coordinates

	love.graphics.setColor(1, 1, 1)
	love.graphics.setFont(assets:font(12))
	love.graphics.print("WASD / arrows to move, Space to shake, Esc to pause", 8, 8)
end

function Pause:update()
	if input:pressed("pause") then
		states:pop()
	end
end

function Pause:draw()
	local w, h = viewport:get_dimensions()
	love.graphics.setColor(0, 0, 0, 0.6)
	love.graphics.rectangle("fill", 0, 0, w, h)
	love.graphics.setColor(1, 1, 1)
	love.graphics.setFont(assets:font(32))
	love.graphics.printf("Paused", 0, h / 2 - 16, w, "center")
end

-- LÖVE callbacks -----------------------------------------------------------

function love.load()
	love.graphics.setDefaultFilter("nearest", "nearest")

	viewport = Viewport:new(640, 360, "expand")
	assets = Assets:new("assets")
	assets:set_font_scale(viewport.render_scale)

	input = Input:new({
		left = { "a", "left", "pad:dpleft" },
		right = { "d", "right", "pad:dpright" },
		up = { "w", "up", "pad:dpup" },
		down = { "s", "down", "pad:dpdown" },
		shake = { "space", "pad:a" },
		pause = { "escape", "pad:start" },
	})

	states = StateManager:new()
	states:push(Game)
end

function love.update(dt)
	-- Some window managers resize the window without a resize event.
	if viewport:is_stale() then
		love.resize(love.graphics.getDimensions())
	end

	states:update(dt)
	input:end_frame()
end

function love.draw()
	viewport:start()
	states:draw()
	viewport:finish()
end

function love.resize(w, h)
	viewport:resize(w, h)
	assets:set_font_scale(viewport.render_scale)
end

-- Input needs these callbacks. States get them too (e.g. Game:keypressed).
for _, name in ipairs({ "keypressed", "keyreleased", "mousepressed", "mousereleased",
	"gamepadpressed", "gamepadreleased", "focus" }) do
	love[name] = function(...)
		input[name](input, ...)
		states:emit(name, ...)
	end
end
```

## States

A state is a plain table with optional methods: `enter(previous, ...)`, `exit()`,
`pause()`, `resume(popped, ...)`, `update(dt)`, `draw()`, plus any LÖVE callback you
forward with `states:emit(name, ...)`.

```lua
states:switch(Game)  -- replace the top state
states:push(Pause)   -- put a state on top
states:pop()         -- back to the one below
```

Only the top state updates and gets events. Set `transparent = true` on a state to draw the
ones beneath it. Extra arguments to `switch`, `push` and `pop` are passed to `enter` and
`resume`.

## Input

```lua
local input = Input:new({
	jump = { "space", "pad:a" },   -- key names, "pad:<button>"
	shoot = { "mouse:1", "x" },    -- "mouse:<button>"
})

input:pressed("jump")              -- went down this frame
input:down("jump")                 -- held
input:released("jump")             -- went up this frame
input:axis("left", "right")        -- -1, 0 or 1 from two actions
```

Forward `keypressed`, `keyreleased`, `mousepressed`, `mousereleased`, `gamepadpressed`,
`gamepadreleased` and `focus` to it, and call `input:end_frame()` at the end of
`love.update`. Losing window focus releases every held input, so keys don't get stuck.

## Viewport

```lua
local viewport = Viewport:new(640, 360, "expand")  -- base size, mode, high_res (default true)

viewport:start()
-- draw the game at 640x360-ish coordinates
viewport:finish()
```

Modes:

- `"expand"`: scales like `"fit"`, then grows the game area to fill the window, so there are
  no borders. The game size is never smaller than the base size, but it changes with the
  window, so read it from `viewport:get_dimensions()` instead of storing it.
- `"fit"`: as large as possible at the base size, with borders when the window's shape
  doesn't match.
- `"integer"`: whole-number scaling only, for crisp pixel art.

With `high_res` on (the default) it draws at the window's real resolution, so text and shapes
stay sharp at any scale while your code still uses game coordinates. Pass `false` for the
classic pixel-art look (drawn at game size, then scaled up) and use a pixel font.

- Call `viewport:resize(w, h)` from `love.resize`. `viewport:is_stale()` catches window
  managers that resize without telling LÖVE (see the example).
- `viewport:to_game(x, y)` converts window coordinates, e.g. from `love.mousepressed`.
  `viewport:get_mouse_position()` gives the mouse in game coordinates.

## Camera

```lua
local camera = Camera:new()                  -- optional: Camera:new(x, y, zoom)
camera:set_viewport(viewport)                -- optional: use the viewport's size and mouse
camera:follow(player, 8)                     -- any table with x, y; 8 = smoothing (0 snaps)
camera:set_bounds(0, 0, level_w, level_h)    -- never show past the level edges
camera:shake(6, 0.4)                         -- intensity, seconds
camera.zoom = 2

camera:update(dt)

camera:attach()
-- draw the world, in world coordinates
camera:detach()
-- draw the HUD, in screen coordinates
```

- Without `set_viewport` it uses the window's size and mouse position.
- `camera:get_mouse_position()` gives the mouse in world coordinates; `to_world` and
  `to_screen` convert any point.
- `camera:get_visible_area()` returns the visible world rectangle, for skipping off-screen
  drawing.
- If the level is smaller than the view (e.g. zoomed out), it's centred.

## Timer

```lua
local timer = Timer:new()
timer:after(1, function() ... end)
timer:every(0.5, spawn_enemy, 10)                   -- optional repeat count
timer:tween(0.3, player, { x = 100 }, "quad_out", on_done)
local handle = timer:after(5, explode)
timer:cancel(handle)

timer:update(dt)
```

Give each state its own timer and update it in the state's `update`: a paused state's
timers then pause too.

Easings: `linear`, `quad_in`, `quad_out`, `quad_in_out`, `cubic_in`, `cubic_out`,
`sine_in_out`, `back_out`, or your own `function(t) return ... end`.

## Assets

```lua
local assets = Assets:new("assets")   -- root folder

assets:image("player.png")            -- assets/images/player.png
assets:font(16)                       -- LÖVE's default font, size 16
assets:font(16, "pixel.ttf")          -- assets/fonts/pixel.ttf
assets:play("jump.wav", 0.8)          -- assets/sounds/jump.wav, can overlap itself
assets:music("theme.ogg"):play()      -- assets/music/theme.ogg, streamed and looping
```

Everything is loaded the first time you ask for it and reused after that. A missing file
raises an error with the full path. If you draw through a high-res viewport, call
`assets:set_font_scale(viewport.render_scale)` after creating or resizing it so text stays
sharp.

## Editor setup

`.luarc.json` sets up [lua-language-server](https://luals.github.io) with LuaJIT and LÖVE's
API, and every module has type annotations for autocomplete.

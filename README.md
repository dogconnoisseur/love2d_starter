# LÖVE Starter

A minimal [LÖVE](https://love2d.org) 11.5 boilerplate: state stack, action-based input,
resolution scaling, timers/tweens and cached asset loading. No external libraries.

```sh
love .
```

## Layout

```
conf.lua                 window / engine config
main.lua                 wires LÖVE callbacks to input + states
lib/core/                reusable engine code
  state_manager.lua      push / pop / switch state stack
  input.lua              action bindings: down / pressed / released / axis
  viewport.lua           fixed game resolution scaled to the window
  timer.lua              after / every / tween + easing
  assets.lua             cached images, fonts, sounds, music
assets/                  images/ sounds/ music/ fonts/
src/
  app.lua                shared context + game resolution settings
  bindings.lua           action -> keys / mouse / gamepad buttons
  states/                main menu, game, pause
```

## States

A state is a plain table with optional methods: `enter(previous, ...)`, `exit()`,
`pause()`, `resume(popped, ...)`, `update(dt)`, `draw()`, plus any LÖVE callback
(`keypressed`, `mousepressed`, `resize`, ...), which `main.lua` forwards to the top state.

```lua
app.states:switch(require("src.states.game_state")) -- replace the top state
app.states:push(require("src.states.pause_state"))  -- put a state on top
app.states:pop()                                    -- back to the one below
```

Only the top state updates. Set `transparent = true` on a state to draw the ones beneath it.

## Input

```lua
app.input:pressed("confirm")         -- went down this frame
app.input:down("left")               -- held
app.input:released("click")          -- went up this frame
app.input:axis("left", "right")      -- -1, 0 or 1
```

Bindings live in `src/bindings.lua`: key names (`"space"`), mouse buttons (`"mouse:1"`)
and gamepad buttons (`"pad:a"`).

## Resolution scaling

The game is drawn at a base size (`app.width` × `app.height` in `src/app.lua`, default
640×360) and scaled to the window. Always use `app.viewport:get_dimensions()` instead of
`love.graphics.getDimensions()` in game code.

- `scale_mode = "expand"` (default): scales like `"fit"`, then grows the game area to fill
  the window, so there are no borders. The game size is never smaller than the base size, but
  it changes with the window, so lay things out from `get_dimensions()` each frame (or in a
  state's `resize(width, height)`, which receives the new game size).
- `scale_mode = "fit"`: fills as much of the window as possible at the base size, with
  borders when the window's shape doesn't match.
- `scale_mode = "integer"`: whole-number scaling only, crisp pixel art, borders if the
  window isn't an exact multiple.

`high_res = true` (default) draws at the window's real resolution, so text and shapes stay
sharp at any scale; game code still uses game coordinates. Set it to `false` for the classic
pixel-art look (everything drawn at game size, then scaled up), and use a pixel font so text
stays crisp.

Mouse callbacks already receive game coordinates. Use `app.viewport:get_mouse_position()`
when polling.

## Timers and tweens

Give each state its own timer and update it in the state's `update`. Because only the top
state updates, a paused state's timers pause too.

```lua
self.timer = core.Timer:new()
self.timer:after(1, function() ... end)
self.timer:every(0.5, spawn_enemy, 10)                  -- optional repeat count
self.timer:tween(0.3, self.player, { x = 100 }, "quad_out", on_done)
local handle = self.timer:after(5, explode)
self.timer:cancel(handle)
```

Easings: `linear`, `quad_in`, `quad_out`, `quad_in_out`, `cubic_in`, `cubic_out`,
`sine_in_out`, `back_out`, or pass your own `function(t) return ... end`.

## Assets

Loaded on first use and cached:

```lua
app.assets:image("player.png")       -- assets/images/player.png
app.assets:font(16)                  -- default font, size 16
app.assets:font(16, "pixel.ttf")     -- assets/fonts/pixel.ttf
app.assets:play("jump.wav", 0.8)     -- assets/sounds, sounds can overlap
app.assets:music("theme.ogg"):play() -- assets/music, streamed and looping
```

## Dev keys

- **F1** toggle debug overlay (FPS, memory, states, scale, mouse position)
- **F5** restart the game
- **F11** toggle fullscreen

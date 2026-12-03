# LÖVE Starter

Popular community libraries for [LÖVE](https://love2d.org) 11.5, collected in `lib/`. Copy
`lib/` into a game folder and require what you need.

| Library | Require | What it does | Version / commit |
|---|---|---|---|
| [hump](https://github.com/vrld/hump) | `lib.hump.gamestate`, `.camera`, `.timer`, `.signal`, `.vector`, `.vector-light`, `.class` | game states, camera, timers + tweens, events, vectors | `08937cc` |
| [baton](https://github.com/tesselode/baton) | `lib.baton` | input: keyboard, mouse and gamepad mapped to named controls | v1.0.2, `6723dd9` |
| [push](https://github.com/Ulydev/push) | `lib.push` | fixed game resolution scaled to the window | v0.4, `9c16581` |
| [classic](https://github.com/rxi/classic) | `lib.classic` | small class / inheritance library | `e561075` |
| [bump](https://github.com/kikito/bump.lua) | `lib.bump` | AABB collision detection and response | v3.1.7, `95d9e40` |
| [anim8](https://github.com/kikito/anim8) | `lib.anim8` | sprite sheet animations | v2.3.1, `bd38def` |
| [lume](https://github.com/rxi/lume) | `lib.lume` | math, table and string helpers | `98847e7` |
| [STI](https://github.com/karai17/Simple-Tiled-Implementation) | `lib.sti` | loads and draws [Tiled](https://www.mapeditor.org) maps; bump and box2d plugins | v1.2.3.0, `9117f09` |

All are MIT-licensed; the license texts are in `lib/licenses/`. Each library's own README,
linked above, documents its full API.

## Using them together

Some things the individual READMEs don't spell out:

- **push v0.4** takes the window size too: `push:setupScreen(game_w, game_h, window_w, window_h, { resizable = true, highdpi = false })`.
  It changes the window mode itself. Call `push:resize(w, h)` from `love.resize`.
- **hump.gamestate + push**: don't use `Gamestate.registerEvents()` for `draw`, because the
  state's draw has to happen between `push:start()` and `push:finish()`. Call
  `Gamestate.update(dt)` and `Gamestate.draw()` yourself.
- **hump.camera inside push**: pass the game size, not the window size:
  `camera:attach(0, 0, game_w, game_h)`. For mouse-to-world coordinates, convert in two steps:
  `local gx, gy = push:toGame(love.mouse.getPosition())` (nil over the black borders), then
  `camera:worldCoords(gx, gy, 0, 0, game_w, game_h)`.
- **baton**: call `input:update()` at the start of `love.update`. Set `input.config.joystick` in
  `love.joystickadded` to support controllers plugged in after startup.
- **hump.timer**: `Timer.new()` gives a separate timer, e.g. one per state, so it pauses with
  that state. Tween easings are strings like `"out-quad"` or `"in-out-back"`.
- **classic vs hump.class**: both are here; pick one. classic uses `Base:extend()` and
  `Child.super.new(self, ...)`.

- **STI**: export maps from Tiled as Lua (File → Export As → `.lua`) and load them with
  `sti("maps/level.lua", { "bump" })`. `map:bump_init(world)` adds every tile or object with
  the custom property `collidable = true` to a bump world. To draw through a camera, pass a
  translation and scale: `map:draw(-cam_x, -cam_y, scale)`.
- **Pixel art**: call `love.graphics.setDefaultFilter("nearest", "nearest")` before loading
  images or maps, keep push's `canvas = true` so everything is drawn at game size and scaled
  up once, and round camera positions with `math.floor` to avoid shimmering and seams
  between tiles.

## Updating a library

Download the new file(s) from the upstream repository over the old ones in `lib/`, then update
the commit in the table above.

## Editor setup

`.luarc.json` sets up [lua-language-server](https://luals.github.io) with LuaJIT and LÖVE's API.

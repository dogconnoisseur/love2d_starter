-- Action -> inputs. See lib/core/input.lua for the format.
return {
	left = { "a", "left", "pad:dpleft" },
	right = { "d", "right", "pad:dpright" },
	up = { "w", "up", "pad:dpup" },
	down = { "s", "down", "pad:dpdown" },

	confirm = { "return", "space", "pad:a" },
	back = { "escape", "backspace", "pad:b" },
	pause = { "escape", "p", "pad:start" },
	quit = { "q" },

	click = { "mouse:1" },
}

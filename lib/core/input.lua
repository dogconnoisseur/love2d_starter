-- Action-based input.
-- Standalone: no other modules needed. local Input = require("lib.core.input")
-- Forward LÖVE's key, mouse, gamepad and focus callbacks to it (see the README).
--
-- Bindings map action names to a list of inputs:
--   keyboard keys:    "space", "a", "left", ...  (love KeyConstant)
--   mouse buttons:    "mouse:1", "mouse:2", ...
--   gamepad buttons:  "pad:a", "pad:start", ...  (love GamepadButton)
--
-- Query with input:down(action), input:pressed(action), input:released(action).
-- Call input:end_frame() once per frame, after everything has been updated.

---@class Input
---@field bindings table<string, string[]>
---@field held table<string, true>
---@field pressed_set table<string, true>
---@field released_set table<string, true>
local Input = {}

Input.__index = Input

---@return Input
function Input:new(bindings)
	local instance = {}

	instance.bindings = bindings
	instance.held = {}
	instance.pressed_set = {}
	instance.released_set = {}

	setmetatable(instance, self)
	return instance
end

local function any_in(self, set, action)
	local inputs = self.bindings[action]
	if inputs == nil then
		error("Input: unknown action '" .. tostring(action) .. "'", 3)
	end
	for i = 1, #inputs do
		if set[inputs[i]] then
			return true
		end
	end
	return false
end

-- Held right now.
---@param action string
---@return boolean
function Input:down(action)
	return any_in(self, self.held, action)
end

-- Went down this frame.
---@param action string
---@return boolean
function Input:pressed(action)
	return any_in(self, self.pressed_set, action)
end

-- Went up this frame.
---@param action string
---@return boolean
function Input:released(action)
	return any_in(self, self.released_set, action)
end

-- -1, 0 or 1 from two opposing actions, e.g. input:axis("left", "right").
---@param negative string
---@param positive string
---@return number
function Input:axis(negative, positive)
	local value = 0
	if self:down(negative) then
		value = value - 1
	end
	if self:down(positive) then
		value = value + 1
	end
	return value
end

function Input:get_bindings(action)
	return self.bindings[action]
end

function Input:end_frame()
	self.pressed_set = {}
	self.released_set = {}
end

function Input:press(input)
	self.held[input] = true
	self.pressed_set[input] = true
end

function Input:release(input)
	if self.held[input] then
		self.held[input] = nil
		self.released_set[input] = true
	end
end

-- LÖVE callbacks (forward these from your main.lua) --

function Input:keypressed(key, _, is_repeat)
	if not is_repeat then
		self:press(key)
	end
end

function Input:keyreleased(key)
	self:release(key)
end

function Input:mousepressed(_, _, button)
	self:press("mouse:" .. button)
end

function Input:mousereleased(_, _, button)
	self:release("mouse:" .. button)
end

function Input:gamepadpressed(_, button)
	self:press("pad:" .. button)
end

function Input:gamepadreleased(_, button)
	self:release("pad:" .. button)
end

-- Release everything when the window loses focus so keys don't get stuck.
function Input:focus(focused)
	if not focused then
		for input in pairs(self.held) do
			self:release(input)
		end
	end
end

return Input

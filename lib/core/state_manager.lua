-- Stack-based state manager.
-- Standalone: no other modules needed. local StateManager = require("lib.core.state_manager")
--
-- A state is a table with any of these optional methods:
--   enter(previous, ...)  pushed or switched to (extra args from push/switch)
--   exit()                popped or switched away from
--   pause()               another state was pushed on top
--   resume(popped, ...)   the state on top was popped (extra args from pop)
--   update(dt), draw()
--   any LÖVE callback name (keypressed, mousepressed, ...) via emit()
--
-- Only the top state updates and receives events. Set `transparent = true`
-- on a state (e.g. a pause menu) to draw the states beneath it too.

---@class StateManager
---@field stack table[]
local StateManager = {}

StateManager.__index = StateManager

local function call(state, name, ...)
	if type(state) == "table" and type(state[name]) == "function" then
		return state[name](state, ...)
	end
end

local function check_state(state, fn_name)
	if type(state) ~= "table" then
		error("StateManager:" .. fn_name .. " - state must be a table, got " .. type(state), 3)
	end
end

---@return StateManager
function StateManager:new()
	local instance = {}
	instance.stack = {}
	setmetatable(instance, self)
	return instance
end

-- Replace the top state.
function StateManager:switch(state, ...)
	check_state(state, "switch")
	local old_state = self:get_current_state()

	call(old_state, "exit")
	self.stack[math.max(#self.stack, 1)] = state
	call(state, "enter", old_state, ...)
end

-- Put a state on top, pausing the current one.
function StateManager:push(state, ...)
	check_state(state, "push")
	local old_state = self:get_current_state()

	call(old_state, "pause")
	table.insert(self.stack, state)
	call(state, "enter", old_state, ...)
end

-- Remove the top state and resume the one below it.
function StateManager:pop(...)
	if #self.stack == 0 then
		error("StateManager:pop - stack is empty", 2)
	end
	local old_state = self:get_current_state()

	call(old_state, "exit")
	table.remove(self.stack)
	call(self:get_current_state(), "resume", old_state, ...)
end

function StateManager:get_current_state()
	return self.stack[#self.stack]
end

-- Forward any event to the current state.
function StateManager:emit(event, ...)
	return call(self:get_current_state(), event, ...)
end

function StateManager:update(dt)
	call(self:get_current_state(), "update", dt)
end

function StateManager:draw()
	local first = #self.stack
	while first > 1 and self.stack[first].transparent do
		first = first - 1
	end
	for i = first, #self.stack do
		call(self.stack[i], "draw")
	end
end

return StateManager

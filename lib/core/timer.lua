-- Delays, repeats and tweens.
-- Standalone: no other modules needed. local Timer = require("lib.core.timer")
--
--   local timer = Timer:new()          -- one per state, so pausing a state pauses its timers
--   timer:after(1, function() ... end)
--   timer:every(0.5, function() ... end, 3)          -- optional repeat count
--   timer:tween(0.3, obj, { x = 100, alpha = 0 }, "quad_out", on_done)
--   timer:cancel(handle)               -- every call above returns a handle
--   timer:update(dt)                   -- call this from your state's update
--
-- A tween changes numeric fields of any table, from their current values to the targets.

---@alias TimerEasing "linear"|"quad_in"|"quad_out"|"quad_in_out"|"cubic_in"|"cubic_out"|"sine_in_out"|"back_out"|fun(t: number): number

---@class TimerHandle

---@class Timer
---@field items table[]
local Timer = {}

Timer.__index = Timer

Timer.easing = {
	linear = function(t)
		return t
	end,
	quad_in = function(t)
		return t * t
	end,
	quad_out = function(t)
		return t * (2 - t)
	end,
	quad_in_out = function(t)
		if t < 0.5 then
			return 2 * t * t
		end
		return -1 + (4 - 2 * t) * t
	end,
	cubic_in = function(t)
		return t * t * t
	end,
	cubic_out = function(t)
		t = t - 1
		return t * t * t + 1
	end,
	sine_in_out = function(t)
		return 0.5 - math.cos(t * math.pi) / 2
	end,
	back_out = function(t)
		local s = 1.70158
		t = t - 1
		return t * t * ((s + 1) * t + s) + 1
	end,
}

---@return Timer
function Timer:new()
	local instance = {}
	instance.items = {}
	setmetatable(instance, self)
	return instance
end

local function add(self, item)
	item.time = 0
	table.insert(self.items, item)
	return item
end

---@param delay number
---@param fn function
---@return TimerHandle
function Timer:after(delay, fn)
	return add(self, { kind = "after", duration = delay, fn = fn })
end

---@param interval number
---@param fn function
---@param count? integer
---@return TimerHandle
function Timer:every(interval, fn, count)
	if interval <= 0 then
		error("Timer:every - interval must be greater than 0", 2)
	end
	return add(self, { kind = "every", duration = interval, fn = fn, count = count })
end

---@param duration number
---@param subject table
---@param target table<string, number>
---@param easing? TimerEasing
---@param on_complete? function
---@return TimerHandle
function Timer:tween(duration, subject, target, easing, on_complete)
	local ease = easing or "linear"
	if type(ease) == "string" then
		ease = Timer.easing[easing or "linear"]
		if ease == nil then
			error("Timer:tween - unknown easing '" .. tostring(easing) .. "'", 2)
		end
	end

	local start = {}
	for key in pairs(target) do
		if type(subject[key]) ~= "number" then
			error("Timer:tween - subject." .. tostring(key) .. " is not a number", 2)
		end
		start[key] = subject[key]
	end

	return add(self, {
		kind = "tween",
		duration = duration,
		subject = subject,
		start = start,
		target = target,
		ease = ease,
		fn = on_complete,
	})
end

function Timer:cancel(handle)
	if handle then
		handle.dead = true
	end
end

function Timer:clear()
	for _, item in ipairs(self.items) do
		item.dead = true
	end
	self.items = {}
end

local function update_item(item, dt)
	item.time = item.time + dt

	if item.kind == "after" then
		if item.time >= item.duration then
			item.dead = true
			item.fn()
		end
	elseif item.kind == "every" then
		while not item.dead and item.time >= item.duration do
			item.time = item.time - item.duration
			if item.count then
				item.count = item.count - 1
				if item.count <= 0 then
					item.dead = true
				end
			end
			item.fn()
		end
	else -- tween
		local t = 1
		if item.duration > 0 then
			t = math.min(item.time / item.duration, 1)
		end
		local e = item.ease(t)
		for key, to in pairs(item.target) do
			local from = item.start[key]
			item.subject[key] = from + (to - from) * e
		end
		if t >= 1 then
			item.dead = true
			if item.fn then
				item.fn()
			end
		end
	end
end

function Timer:update(dt)
	-- Items added during this update start next frame.
	local items = self.items
	for i = 1, #items do
		if not items[i].dead then
			update_item(items[i], dt)
		end
	end

	-- Remove finished/cancelled items.
	local j = 1
	for i = 1, #items do
		local item = items[i]
		items[i] = nil
		if not item.dead then
			items[j] = item
			j = j + 1
		end
	end
end

return Timer

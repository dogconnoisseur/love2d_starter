-- Loads assets on first use and caches them.
-- Standalone: no other modules needed. local Assets = require("lib.core.assets")
--
--   assets:image("player.png")         -- assets/images/player.png
--   assets:font(16)                    -- LÖVE's default font at size 16 (in game units)
--   assets:font(16, "pixel.ttf")       -- assets/fonts/pixel.ttf at size 16
--   assets:sound("jump.wav")           -- assets/sounds/jump.wav (static Source)
--   assets:music("theme.ogg")          -- assets/music/theme.ogg (streamed Source)
--   assets:play("jump.wav", 0.8)       -- play a sound; overlapping plays are fine

---@class Assets
---@field root string
---@field images table<string, love.Image>
---@field fonts table<string, table<number, love.Font>>
---@field font_scale number fonts are rendered at size * font_scale pixels
---@field sounds table<string, love.Source>
---@field music_sources table<string, love.Source>
local Assets = {}

Assets.__index = Assets

---@return Assets
function Assets:new(root)
	local instance = {}

	instance.root = root or "assets"
	instance.images = {}
	instance.fonts = {}
	instance.font_scale = 1
	instance.sounds = {}
	instance.music_sources = {}

	setmetatable(instance, self)
	return instance
end

function Assets:path(folder, name)
	local path = self.root .. "/" .. folder .. "/" .. name
	if love.filesystem.getInfo(path) == nil then
		error("Assets: file not found: " .. path, 3)
	end
	return path
end

---@param name string
---@return love.Image
function Assets:image(name)
	local image = self.images[name]
	if image == nil then
		image = love.graphics.newImage(self:path("images", name))
		self.images[name] = image
	end
	return image
end

-- Re-renders fonts at a new pixel density, for sharp text when drawing scaled
-- (pass the viewport's render_scale). Leave at 1 if you don't scale.
---@param scale number
function Assets:set_font_scale(scale)
	if scale ~= self.font_scale then
		self.font_scale = scale
		self.fonts = {}
	end
end

---@param size number
---@param name? string
---@return love.Font
function Assets:font(size, name)
	local key = name or "default"
	local by_size = self.fonts[key]
	if by_size == nil then
		by_size = {}
		self.fonts[key] = by_size
	end

	local font = by_size[size]
	if font == nil then
		if name then
			font = love.graphics.newFont(self:path("fonts", name), size, "normal", self.font_scale)
		else
			font = love.graphics.newFont(size, "normal", self.font_scale)
		end
		by_size[size] = font
	end
	return font
end

---@param name string
---@return love.Source
function Assets:sound(name)
	local source = self.sounds[name]
	if source == nil then
		source = love.audio.newSource(self:path("sounds", name), "static")
		self.sounds[name] = source
	end
	return source
end

---@param name string
---@return love.Source
function Assets:music(name)
	local source = self.music_sources[name]
	if source == nil then
		source = love.audio.newSource(self:path("music", name), "stream")
		source:setLooping(true)
		self.music_sources[name] = source
	end
	return source
end

-- Plays a copy of a sound so the same sound can overlap itself.
---@param name string
---@param volume? number
---@param pitch? number
---@return love.Source
function Assets:play(name, volume, pitch)
	local source = self:sound(name):clone()
	source:setVolume(volume or 1)
	source:setPitch(pitch or 1)
	source:play()
	return source
end

return Assets

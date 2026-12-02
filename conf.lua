function love.conf(t)
	t.identity = "love2d_starter" -- save directory name
	t.version = "11.5"
	t.console = false

	t.window.title = "LÖVE Starter"
	t.window.width = 1280
	t.window.height = 720
	t.window.minwidth = 640
	t.window.minheight = 360
	t.window.resizable = true
	t.window.vsync = 1
end

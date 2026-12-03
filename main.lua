function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")

    player = { x = 400, y = 300, size = 32, speed = 200 }
end

function love.update(dt)
    if love.keyboard.isDown("left", "a")  then player.x = player.x - player.speed * dt end
    if love.keyboard.isDown("right", "d") then player.x = player.x + player.speed * dt end
    if love.keyboard.isDown("up", "w")    then player.y = player.y - player.speed * dt end
    if love.keyboard.isDown("down", "s")  then player.y = player.y + player.speed * dt end
end

function love.draw()
    love.graphics.rectangle("fill", player.x, player.y, player.size, player.size)
    love.graphics.print("FPS: " .. love.timer.getFPS(), 10, 10)
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end

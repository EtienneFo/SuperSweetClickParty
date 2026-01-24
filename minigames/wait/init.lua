-- Minijeu "Attends le cactus"
-- Le joueur doit attendre 5 secondes sans cliquer pour gagner

local Minigame = {}

function Minigame:enter(difficulty)
    self.cactus = love.graphics.newImage("minigames/wait/assets/cactus.png")
    self.main = love.graphics.newImage("minigames/wait/assets/main.png")
    self.main_blesse = love.graphics.newImage("minigames/wait/assets/main_blesse.png")
    self.aie = love.audio.newSource("minigames/wait/assets/aie.ogg", "static")
    self.music = love.audio.newSource("minigames/wait/assets/bouclebatterieminimalistebaton-cropped.ogg", "stream")
    self.music:setLooping(true)
    self.music:play()
    self.state = "waiting"
    self.timer = 0
    self.winTime = 5
    self.cactusW, self.cactusH = self.cactus:getWidth(), self.cactus:getHeight()
    self.handW, self.handH = self.main:getWidth(), self.main:getHeight()
    local winW, winH = love.graphics.getWidth(), love.graphics.getHeight()
    -- scaling pour letterbox/pillarbox
    self.scale = math.min(winW / self.cactusW, winH / self.cactusH, 1)
    self.centerX = winW / 2
    self.centerY = winH / 2
    self.won = false
    self.lost = false
    self.lostTimer = 0 -- reset du lostTimer
end

function Minigame:update(dt)
    if self.state == "waiting" then
        self.lostTimer = 0 -- reset du lostTimer si retour à waiting
        self.timer = self.timer + dt
        if self.timer >= self.winTime then
            self.state = "won"
            self.won = true
        end
    end
    if self.state == "lost" then
        self.lost = true
        self.lostTimer = (self.lostTimer or 0) + dt
        if self.lostTimer >= 1 then -- délai d'1 seconde avant de retourner "lost"
            return "lost"
        end
    end
    if self.state == "won" then
        return "won"
    end
    return nil
end

function Minigame:mousepressed(x, y, button)
    if self.state == "waiting" and button == 1 then
        self.state = "lost"
        if self.aie then
            self.aie:stop()
            self.aie:play()
        end
    end
end

function Minigame:leave()
    if self.music then
        self.music:stop()
    end
end

function Minigame:draw()
    -- Fond couleur unie
    local winW, winH = love.graphics.getWidth(), love.graphics.getHeight()
    -- scaling pour letterbox/pillarbox
    self.scale = math.min(winW / self.cactusW, winH / self.cactusH, 1)
    self.centerX = winW / 2
    self.centerY = winH / 2
    love.graphics.clear(0.9, 0.85, 0.7) -- beige clair
    -- Cactus centré et mis à l'échelle
    love.graphics.draw(self.cactus, self.centerX, self.centerY, 0, self.scale, self.scale, self.cactusW/2, self.cactusH/2)
    -- Main centrée (au-dessus du cactus)
    if self.state == "lost" then
        love.graphics.draw(self.main_blesse, self.centerX, self.centerY, math.rad(-30), self.scale, self.scale, self.handW/2, self.handH/2)
    else
        love.graphics.draw(self.main, self.centerX, self.centerY, 0, self.scale, self.scale, self.handW/2, self.handH/2)
    end
end

return Minigame

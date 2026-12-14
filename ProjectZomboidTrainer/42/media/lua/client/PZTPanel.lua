require "ISUI/ISPanel"
require "ISUI/ISButton"

local Panel = ISPanel:derive("PZTPanel")
local panel

local function activePlayer()
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return nil end
    if not isMultiplayer() then return player end
    local role = player:getRole()
    if isClient() and role and role:hasCapability(Capability.ToggleGodModHimself) then
        return player
    end
end

local function closePanel()
    if panel then
        panel:removeFromUIManager()
        panel = nil
    end
end

function Panel:toggleGodMode()
    local player = activePlayer()
    if not player then return end
    player:setGodMod(not player:isGodMod())
    if isClient() then sendPlayerExtraInfo(player) end
end

function Panel:createChildren()
    ISPanel.createChildren(self)
    local button = ISButton:new(16, 50, self.width - 32, 34, "God Mode", self, Panel.toggleGodMode)
    button:initialise()
    self:addChild(button)
    self.godButton = button
end

function Panel:prerender()
    local player = activePlayer()
    if not player then
        closePanel()
        return
    end
    ISPanel.prerender(self)
    self:drawText("Project Zomboid Trainer", 16, 13, 1, 1, 1, 1, UIFont.Medium)
    self:drawText("F6  /  Close", 16, 96, 0.72, 0.78, 0.8, 1, UIFont.Small)
    local enabled = player:isGodMod()
    if self.lastEnabled ~= enabled then
        self.godButton:setTitle(enabled and "God Mode: ON" or "God Mode: OFF")
        self.lastEnabled = enabled
    end
end

local function onKeyPressed(key)
    if key ~= Keyboard.KEY_F6 then return end
    if panel then
        closePanel()
    elseif activePlayer() then
        panel = Panel:new(50, 90, 320, 126)
        panel.moveWithMouse = true
        panel.backgroundColor = { r = 0.06, g = 0.08, b = 0.09, a = 0.96 }
        panel:initialise()
        panel:addToUIManager()
    end
end

Events.OnKeyPressed.Add(onKeyPressed)
Events.OnPlayerDeath.Add(closePanel)

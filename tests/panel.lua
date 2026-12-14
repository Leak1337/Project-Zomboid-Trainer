local visible, press, die
local multiplayer = false
local player = { god = false, dead = false }
function player:isDead() return self.dead end
function player:isGodMod() return self.god end
function player:setGodMod(value) self.god = value end
function isMultiplayer() return multiplayer end
function isClient() return multiplayer end
Capability = { ToggleGodModHimself = "self" }
local allowed, updates = false, 0
function player:getRole() return self end
function player:hasCapability(cap) return allowed and cap == "self" end
function sendPlayerExtraInfo(target)
    assert(multiplayer and target == player)
    updates = updates + 1
end
function getSpecificPlayer(index)
    assert(index == 0)
    return player
end

Keyboard = { KEY_F6 = 64 }
UIFont = {}
Events = {
    OnKeyPressed = { Add = function(fn) press = fn end },
    OnPlayerDeath = { Add = function(fn) die = fn end }
}
local function noop() end
ISPanel = { initialise = noop, createChildren = noop, prerender = noop, drawText = noop }
function ISPanel:derive() return setmetatable({}, { __index = self }) end
function ISPanel:new(x, y, width)
    return setmetatable({ width = width }, { __index = self })
end
function ISPanel:addChild(child) self.button = child end
function ISPanel:addToUIManager()
    self:createChildren()
    visible = self
end
function ISPanel:removeFromUIManager() visible = nil end
ISButton = {}
function ISButton:new(x, y, width, height, title, target, callback)
    return {
        initialise = noop,
        setTitle = function(self, value) self.title = value end,
        click = function() callback(target) end
    }
end
package.loaded["ISUI/ISPanel"] = true
package.loaded["ISUI/ISButton"] = true
dofile("ProjectZomboidTrainer/42/media/lua/client/PZTPanel.lua")

press(1)
assert(not visible)
multiplayer = true
press(64)
assert(not visible)
multiplayer = false
press(64)
visible:prerender()
assert(visible.button.title == "God Mode: OFF")
visible.button.click()
visible:prerender()
assert(player.god and visible.button.title == "God Mode: ON")
press(64)
assert(not visible and player.god)
press(64)
visible.button.click()
assert(not player.god)
press(64)
multiplayer, allowed = true, true
press(64)
visible.button.click()
assert(player.god and updates == 1)
allowed = false
visible.button.click()
visible:prerender()
assert(not visible and player.god and updates == 1)
allowed = true
press(64)
assert(visible)
player.dead = true
die()
press(64)
assert(not visible)
print("Panel smoke test passed")

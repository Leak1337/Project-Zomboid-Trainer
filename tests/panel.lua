local visible, press, die, allowed
local multiplayer, updates = false, 0
local player = { stats = {}, values = {} }
local function noop() end
function player:isDead() return self.dead end
function player:getRole() return self end
function player:hasCapability(cap) return cap == allowed end
function player:getStats() return self end
function player:set(stat, value) self.stats[stat] = value end
function getSpecificPlayer(index) assert(index == 0) return player end
function isMultiplayer() return multiplayer end
function isClient() return multiplayer end
function sendPlayerExtraInfo(target)
    assert(multiplayer and target == player)
    updates = updates + 1
end
Keyboard = { KEY_F6 = 64 }
UIFont = {}
function getTextManager() return { getFontHeight = function() return 16 end } end
Events = {
    OnKeyPressed = { Add = function(fn) press = fn end },
    OnPlayerDeath = { Add = function(fn) die = fn end }
}
ISPanel = { initialise = noop, createChildren = noop, prerender = noop, drawText = noop, addChild = noop }
function ISPanel:derive() return setmetatable({}, { __index = self }) end
function ISPanel:new(x, y, width, height)
    return setmetatable({ width = width, height = height }, { __index = self })
end
function ISPanel:addToUIManager() self:createChildren() visible = self end
function ISPanel:removeFromUIManager() visible = nil end
ISButton = {}
function ISButton:new(x, y, width, height, title, target, callback)
    return {
        initialise = noop, setVisible = noop,
        setEnable = function(self, value) self.enable = value end,
        setTitle = function(self, value) self.title = value end,
        click = function(self) callback(target, self) end
    }
end
package.loaded["ISUI/ISPanel"] = true
package.loaded["ISUI/ISButton"] = true
package.path = "ProjectZomboidTrainer/42/media/lua/client/?.lua;" .. package.path
require "PZTPanel"
CharacterStat = {}
ISAdminPowerUI = { OptionById = {} }
local function register(id)
    assert(not ISAdminPowerUI.OptionById[id])
    ISAdminPowerUI.OptionById[id] = {
        capability = id,
        getValue = function(ctx) return ctx.player.values[id] end,
        setValue = function(ctx, value) ctx.player.values[id] = value end
    }
end
for _, category in ipairs(PZTCatalog) do
    for _, row in ipairs(category.rows) do
        if category.stats then CharacterStat[row[1]] = row[1] else register(row[1]) end
    end
end
press(1)
assert(not visible)
press(64)
for i, category in ipairs(PZTCatalog) do
    visible.tabs[i]:click()
    visible:prerender()
    for j, row in ipairs(category.rows) do
        local button = visible.rows[j]
        assert(button.enable)
        button:click()
        visible:prerender()
        if category.stats then
            assert(player.stats[row[1]] == 0)
        else
            assert(player.values[row[1]] and button.title:match("ON$"))
            button:click()
            assert(not player.values[row[1]])
        end
    end
end
multiplayer = true
player.stats.HUNGER = 1
visible:prerender()
assert(not visible.rows[1].enable)
visible.rows[1]:click()
assert(player.stats.HUNGER == 1)
visible.tabs[1]:click()
allowed = "GodMod"
visible:prerender()
assert(visible.rows[1].enable and not visible.rows[2].enable)
visible.rows[1]:click()
allowed = nil
visible.rows[1]:click()
assert(player.values.GodMod and updates == 1)
press(64)
assert(not visible)
press(64)
ISAdminPowerUI = nil
visible:prerender()
assert(not visible.rows[1].enable)
player.dead = true
die()
press(64)
assert(not visible)
print("Panel smoke test passed")

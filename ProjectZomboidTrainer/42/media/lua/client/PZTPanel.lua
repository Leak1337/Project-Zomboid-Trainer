require "ISUI/ISPanel"
require "ISUI/ISButton"
require "PZT/Catalog"

local Panel = ISPanel:derive("PZTPanel")
local panel
local selected = 1
local accent = { r = 0.10, g = 0.39, b = 0.33, a = 1 }
local neutral = { r = 0.12, g = 0.16, b = 0.19, a = 1 }
local rowHeight = math.max(40, getTextManager():getFontHeight(UIFont.Small) + 18)

local function activePlayer()
    local player = getSpecificPlayer(0)
    if player and not player:isDead() then return player end
end

local function closePanel()
    if panel then
        panel:removeFromUIManager()
        panel = nil
    end
end

local function resolve(player, category, row)
    if category.stats then
        if isMultiplayer() then return nil, "Solo only" end
        local stat = CharacterStat and CharacterStat[row[1]]
        if not stat then return nil, "Unavailable" end
        return stat
    end
    local options = ISAdminPowerUI and ISAdminPowerUI.OptionById
    local option = options and options[row[1]]
    if not option then return nil, "Unavailable" end
    if isMultiplayer() then
        local role = player:getRole()
        if not isClient() or not role or not option.capability or
                not role:hasCapability(option.capability) then
            return nil, "Locked"
        end
    end
    return option
end

local function apply(player, category, option)
    if category.stats then
        player:getStats():set(option, 0)
        return
    end
    local context = { player = player }
    option.setValue(context, not option.getValue(context))
    if isClient() then sendPlayerExtraInfo(player) end
end

function Panel:activate(button)
    local player = activePlayer()
    if not player then return closePanel() end
    local category = PZTCatalog[selected]
    local row = category.rows[button.index]
    local option, reason = resolve(player, category, row)
    if not option then
        self.message = reason
        return
    end
    local ok, err = pcall(apply, player, category, option)
    if not ok then
        print("[PZT] " .. row[1] .. ": " .. tostring(err))
        self.message = "Action failed. Check console.txt."
    elseif category.stats then
        self.message = row[2] .. " completed."
    else
        self.message = nil
    end
end

function Panel:selectTab(button)
    selected = button.index
    self.message = nil
end

local function addButton(parent, x, y, width, title, action, index)
    local button = ISButton:new(x, y, width, rowHeight - 6, title, parent, action)
    button.index = index
    button:initialise()
    parent:addChild(button)
    return button
end

function Panel:createChildren()
    ISPanel.createChildren(self)
    self.tabs = {}
    self.rows = {}
    local count = 0
    for i, category in ipairs(PZTCatalog) do
        self.tabs[i] = addButton(self, 16, 60 + (i-1)*rowHeight, 126,
            category.name, Panel.selectTab, i)
        count = math.max(count, #category.rows)
    end
    for i = 1, count do
        self.rows[i] = addButton(self, 154, 60 + (i-1)*rowHeight,
            self.width - 170, "", Panel.activate, i)
    end
    addButton(self, self.width - 104, 10, 88, "F6  Close", closePanel)
end

function Panel:refreshRow(button, player, category, row)
    button:setVisible(row ~= nil)
    if not row then return end
    local option, state = resolve(player, category, row)
    local enabled = false
    if option and category.stats then
        state = "Apply"
    elseif option then
        local ok, value = pcall(option.getValue, { player = player })
        if ok then
            enabled = value
            state = value and "ON" or "OFF"
        else
            option, state = nil, "Unavailable"
        end
    end
    local title = row[2] .. "   /   " .. state
    if button.title ~= title then button:setTitle(title) end
    button:setEnable(option ~= nil)
    button.backgroundColor = enabled and accent or neutral
end

function Panel:prerender()
    local player = activePlayer()
    if not player then return closePanel() end
    ISPanel.prerender(self)
    self:drawText("Project Zomboid Trainer", 16, 15, 1, 1, 1, 1, UIFont.Medium)
    for i, tab in ipairs(self.tabs) do
        tab.backgroundColor = selected == i and accent or neutral
    end
    local category = PZTCatalog[selected]
    for i, button in ipairs(self.rows) do
        self:refreshRow(button, player, category, category.rows[i])
    end
    local hint = isMultiplayer() and "Multiplayer  /  Locked actions require a server role."
        or "Single-player  /  Closing the panel keeps your settings."
    self:drawText(self.message or hint, 16, self.height - 32, 0.71, 0.84, 0.84, 1, UIFont.Small)
end

local function onKeyPressed(key)
    if key ~= Keyboard.KEY_F6 then return end
    if panel then return closePanel() end
    if not activePlayer() then return end
    local count = #PZTCatalog
    for _, category in ipairs(PZTCatalog) do count = math.max(count, #category.rows) end
    panel = Panel:new(50, 90, 550, 100 + count * rowHeight)
    panel.moveWithMouse = true
    panel.backgroundColor = { r = 0.045, g = 0.065, b = 0.08, a = 0.97 }
    panel:initialise()
    panel:addToUIManager()
end

Events.OnKeyPressed.Add(onKeyPressed)
Events.OnPlayerDeath.Add(closePanel)

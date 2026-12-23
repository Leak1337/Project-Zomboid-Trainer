require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISTextEntryBox"
require "PZT/Actions"

local Panel = ISPanel:derive("PZTPanel")
local A = PZTActions
local panel, lastX, lastY
local selected = 1
local activeTab
for i, category in ipairs(PZTCatalog) do
    if category.kind == "active" then activeTab = i end
end
local size = 7
local font = UIFont.Small
local metrics = getTextManager()
local function measure(s) return metrics:MeasureStringX(font, s) end
local gap = 16
local stride, top
local nav = math.max(136, measure("Favorites") + 40)
local pinWidth = math.max(64, measure("Unpin") + 18)
local actionWidth = math.max(116, measure("Unavailable") + 22)
local first = nav + gap * 2
local function layout(core, prefs)
    local scale = PZTSettings.value(prefs,"Scale")/100
    local minRow = metrics:getFontHeight(font) + 12
    local maxRow = math.floor((core:getScreenHeight()-40)/(#PZTCatalog+3))
    stride = math.max(minRow, math.min(maxRow, math.floor((metrics:getFontHeight(font)+27)*scale)))
    top = stride+32
    local textWidth = 0
    for _, group in ipairs(PZTCatalog) do
        for _, row in ipairs(group.rows) do
            if not row.trait and not row.skill then textWidth = math.max(textWidth, measure(row[2])) end
        end
    end
    local minimum = first+textWidth+actionWidth+pinWidth+76
    return math.max(minimum, math.min(math.floor(730*scale),core:getScreenWidth()-16)), top+(#PZTCatalog+2)*stride
end

local function color(r,g,b) return {r=r, g=g, b=b, a=1} end
local dark = color(0.06,0.085,0.105)
local stripe = color(0.10,0.135,0.16)
local neutral = color(0.16,0.21,0.25)
local teal = color(0.055,0.38,0.32)
local amber = color(0.58,0.31,0.09)
local hover = color(0.17,0.42,0.43)

-- Five-pixel glyphs scale without textures or a custom font.
local glyphs = {
    power = {"00100","10101","10101","10001","01110"},
    stat = {"00100","00100","11111","00100","00100"},
    health = {"01010","11111","11111","01110","00100"},
    character = {"00100","01110","00100","01110","11111"},
    editor = {"11111","10001","11111","10001","11111"},
    travel = {"01110","10001","10101","01010","00100"},
    setting = {"01000","11111","00000","11111","00010"},
}
local function icon(self, kind, x, y, bright)
    local glyph = glyphs[kind] or glyphs.power
    for line, pixels in ipairs(glyph) do
        for col=1,5 do
            if pixels:sub(col,col) == "1" then
                self:drawRect(x+2*col,y+2*line,2,2,bright and 1 or 0.74,0.4,0.91,0.8)
            end
        end
    end
end

local function playerNow()
    local player = getSpecificPlayer(0)
    if player and not player:isDead() then return player end
end

local function closePanel()
    if not panel then return end
    lastX, lastY = panel:getX(), panel:getY()
    panel.search:unfocus()
    panel:removeFromUIManager()
    panel = nil
end

local function style(b, title, enabled, fill)
    if b.title ~= title then b:setTitle(title) end
    -- ISButton:setEnable mutates its current color table.
    if b.enable ~= enabled then
        b.backgroundColor = color(0,0,0)
        b:setEnable(enabled)
    end
    b.backgroundColor = enabled and fill or dark
end

local function button(parent, x, y, width, title, callback, index)
    local b = ISButton:new(x, y, width, stride-8, title, parent, callback)
    b.index = index
    b:initialise()
    parent:addChild(b)
    b.backgroundColor = neutral
    b.backgroundColorMouseOver = hover
    return b
end

function Panel:resetFeedback()
    self.pending = nil
    self.pendingState = nil
    self.message = nil
end

function Panel:filter(refresh)
    local query = string.lower(self.search:getText())
    if self.query == query and not refresh then return end
    self.query = query
    self.detail = nil
    if not refresh then self:resetFeedback() end
    local results = {}
    for i, category in ipairs(PZTCatalog) do
        for _, row in ipairs(category.rows) do
            local match = query ~= "" and string.find(row.search, query, 1, true)
            if query ~= "" and not match and row.kind == "power" then
                local solo = PZTProtection.option(self.owner,row[1]) or PZTSolo.option(self.owner,row[1])
                match = solo and string.find(string.lower(solo.label),query,1,true)
            end
            if match or (query == "" and (selected == i or
                    (selected == 0 and self.prefs.pins[row[1]]))) then
                table.insert(results, row)
            end
        end
    end
    if selected == activeTab and query == "" then
        for _, row in ipairs(A.active(self.owner)) do table.insert(results,row) end
        self.refreshAt = getTimestampMs()+500
    end
    self.results = results
    self.pages = math.max(1, math.ceil(#results / size))
    self.page = math.min(self.page, self.pages)
end

function Panel:selectTab(b)
    selected = b.index
    self.changedAt = getTimestampMs()
    self.search:setText("")
    self.search:unfocus()
    self.page = 1
    self.query = nil
    self:filter()
end

function Panel:turnPage(b)
    self.page = math.max(1, math.min(self.pages, self.page + b.index))
    self:resetFeedback()
end

function Panel:pin(b)
    if self ~= panel then return end
    local row = b.row
    if not row or string.lower(self.search:getText()) ~= self.query then return end
    if self.results[(self.page-1)*size+b.slot] ~= row then return end
    local pins = self.prefs.pins
    pins[row[1]] = not pins[row[1]] or nil
    self.query = nil
    self:filter()
end

-- Bind confirmation to the target the player reviewed on the first click.
local function confirmationState(player,row)
    if row.kind == "active" then
        local ids = {}
        for _,power in ipairs(A.active(player)) do table.insert(ids,power[1]) end
        return table.concat(ids,",")
    elseif row.kind == "travel" then
        local place = A.preferences(player).places[row[4]]
        if type(place) == "table" then
            return tostring(place.x) .. "," .. tostring(place.y) .. "," .. tostring(place.z)
        end
    elseif row.trait then
        local _,state = A.resolve(player,row)
        return state
    end
end

local openPanel

function Panel:activate(b)
    if self ~= panel then return end
    local player = playerNow()
    if player ~= self.owner then return closePanel() end
    local row = b.row
    if not row or not b.enable or string.lower(self.search:getText()) ~= self.query then return end
    if self.results[(self.page-1)*size+b.slot] ~= row then return end
    if row.kind == "power" and isMultiplayer() then
        local _, current = A.resolve(player,row)
        if current ~= b.powerState then
            self:resetFeedback()
            self.message = "Player state or permissions changed. Review the switch."
            self.untilTime = getTimestampMs()+4500
            if selected == activeTab and self.query == "" then self:filter(true) end
            return
        end
    end
    if selected == activeTab and self.query == "" and row.kind ~= "active" then
        if row.kind == "speed" or row[1] == "XPBoost" then self:resetFeedback() end
        if row[1] == "XPBoost" then
            PZTCharacter.stop(player)
            return self:filter(true)
        end
        if row.kind == "speed" then
            PZTSurvival.stop(player,row)
            return self:filter(true)
        end
        local _, state = A.resolve(player,row)
        if state ~= "ON" then return self:filter(true) end
    end
    local now = getTimestampMs()
    local confirmed = self.pending == row and now < self.untilTime
    if confirmed then confirmed = self.pendingState == confirmationState(player,row) end
    self:resetFeedback()
    local ok, message, result = pcall(A.execute, player, row, confirmed)
    if not ok then
        A.report("execute/" .. row[1], message)
        message = "Action failed. See console.txt for details."
    elseif result == "details" then
        self.detail, self.returnPage = row.skill, self.page
        self.results = PZTCharacter.details(row)
        self.pages, self.page = 1, 1
        return
    elseif result == "back" then
        self.page, self.query = self.returnPage, nil
        return self:filter()
    elseif result == "reopen" then
        local query = self.search:getText()
        closePanel()
        openPanel(player)
        panel.search:setText(query)
        return
    elseif result == "items" then
        closePanel()
        return PZTItemBrowser.open(player,openPanel)
    elseif result == "close" then
        return closePanel()
    elseif result == "confirm" then
        self.pending = row
        self.pendingState = confirmationState(player,row)
    end
    self.message = message
    self.untilTime = now + 4500
    if selected == activeTab and self.query == "" then self:filter(true) end
end

function Panel:createChildren()
    ISPanel.createChildren(self)
    self.page = 1
    self.tabs, self.rows = {}, {}
    local right = self.width - gap
    local searchX = math.max(first, metrics:MeasureStringX(UIFont.Medium, "Zomboid Trainer") + 42)
    self.search = ISTextEntryBox:new("", searchX, gap, right - searchX - actionWidth - 10, stride-8)
    self.search:initialise()
    self:addChild(self.search)
    self.search:setMaxTextLength(64)
    self.search:setPlaceholderText("Search all actions")
    self.search:setClearButton(true)
    button(self, right-actionWidth, gap, actionWidth, PZTSettings.value(self.prefs,"Key") .. "   Close", closePanel)
    self.tabs[0] = button(self, gap, top, nav, "Favorites", Panel.selectTab, 0)
    self.tabs[0].tooltip = "Actions you pinned for quick access."
    for i, category in ipairs(PZTCatalog) do
        self.tabs[i] = button(self, gap, top+i*stride, nav, category.name, Panel.selectTab, i)
        self.tabs[i].tooltip = category.name .. "  /  " .. #category.rows .. " actions"
    end
    for i=1,size do
        local y = top + (i-1)*stride
        self.rows[i] = {
            pin = button(self, right-pinWidth, y, pinWidth, "Pin", Panel.pin),
            action = button(self, right-pinWidth-actionWidth-8, y, actionWidth, "", Panel.activate),
        }
        self.rows[i].action.slot = i
        self.rows[i].pin.slot = i
    end
    local y = top+size*stride
    self.prev = button(self, right-2*pinWidth-8, y, pinWidth, "<", Panel.turnPage, -1)
    self.next = button(self, right-pinWidth, y, pinWidth, ">", Panel.turnPage, 1)
    self:filter()
end

function Panel:drawRow(slot, row, i)
    local action, pin = slot.action, slot.pin
    if not slot.initialized or row ~= action.row then
        slot.initialized = true
        action.row, pin.row = row, row
        action:setVisible(row ~= nil)
        pin:setVisible(row ~= nil and not row.detail)
    end
    if not row then return end
    local y = top+(i-1)*stride
    self:drawRect(first,y,self.width-first-gap,stride-8,1,stripe.r,stripe.g,stripe.b)
    local option, state, hint = A.resolve(self.owner, row)
    action.powerState = row.kind == "power" and state or nil
    if self.pending == row and not option then self:resetFeedback() end
    local active = state == "ON" or state == "ON (locked)" or PZTSurvival.enabled(self.owner,row) or PZTCharacter.enabled(self.owner,row)
    if active then self:drawRect(first,y,3,stride-8,1,0.18,0.84,0.68) end
    icon(self,row.kind,first+8,y+math.floor((stride-8)/2)-7,active)
    local title = row.kind == "power" and option and option.label or row[2]
    if slot.labelSource ~= title then
        slot.labelSource, slot.label = title, title
        local limit = self.width - first - gap - actionWidth - pinWidth - 48
        if measure(slot.label) > limit then
            local clipped = ""
            for index=1,#title do
                local ch = string.sub(title,index,index)
                if measure(clipped .. ch .. "...") > limit then break end
                clipped = clipped .. ch
            end
            slot.label = clipped .. "..."
        end
    end
    self:drawText(slot.label,first+30,y+(stride-8-metrics:getFontHeight(font))/2,0.93,0.96,0.98,1,font)
    local pending = self.pending == row and option ~= nil
    local stopSpeed = selected == activeTab and self.query == "" and row.kind == "speed"
    style(action, pending and "Confirm" or stopSpeed and "Restore" or state, option ~= nil,
        pending and amber or active and teal or neutral)
    action.tooltip = stopSpeed and "Restore the original movement modifier." or hint or ("Toggle " .. row[2] .. " for your character.")
    if row[1] == "XPBoost" and selected == activeTab and self.query == "" then
        action.tooltip = "Restore normal XP rewards."
    end
    if slot.label ~= title then action.tooltip = title .. " / " .. action.tooltip end
    local pinned = self.prefs.pins[row[1]]
    pin.tooltip = pinned and "Remove from Favorites" or "Add to Favorites"
    style(pin, pinned and "Unpin" or "Pin", true, pinned and teal or neutral)
end

function Panel:prerender()
    if playerNow() ~= self.owner then return closePanel() end
    ISPanel.prerender(self)
    if self.search:getText() ~= self.lastText then
        self.lastText = self.search:getText()
        self.page = 1
        self:filter()
    end
    if self.message and getTimestampMs() >= self.untilTime then self:resetFeedback() end
    if selected == activeTab and self.query == "" and getTimestampMs() >= self.refreshAt then
        self:filter(true)
    end
    local progress = math.min(1,(getTimestampMs()-self.changedAt)/180)
    self:drawRect(0,0,self.width*progress,3,1,0.16,0.78,0.63)
    self:drawRect(first-9,top,1,(#PZTCatalog+1)*stride-8,0.7,0.23,0.33,0.37)
    self:drawText("Zomboid Trainer",gap,19,0.94,0.98,1,1,UIFont.Medium)
    for i=0,#PZTCatalog do
        self.tabs[i].backgroundColor = self.query == "" and selected == i and teal or stripe
    end
    for i, slot in ipairs(self.rows) do
        self:drawRow(slot, self.results[(self.page-1)*size+i], i)
    end
    if #self.results == 0 then
        local empty = self.query == "" and "Use Pin to add actions here." or "No matches. Try another search."
        self:drawText(empty,first+10,top+10,0.72,0.80,0.83,1,font)
    end
    local paging = self.pages > 1
    self.prev:setVisible(paging)
    self.next:setVisible(paging)
    style(self.prev, "<", self.page > 1, neutral)
    style(self.next, ">", self.page < self.pages, neutral)
    local label = #self.results == 1 and "1 action" or (#self.results .. " actions")
    if selected == activeTab and self.query == "" then label = (#self.results-1) .. " active" end
    if paging then label = label .. "    /    Page " .. self.page .. " of " .. self.pages end
    if self.detail then
        label = self.detail:getName() .. "   /   Level " .. self.owner:getPerkLevel(self.detail) ..
            "   /   " .. math.floor(self.owner:getXp():getXP(self.detail)) .. " XP"
    end
    self:drawText(label,first+10,top+stride*size+8,0.71,0.79,0.83,1,font)
    local mode = isMultiplayer() and "Multiplayer   /   Server permissions apply" or "Single-player"
    if not isMultiplayer() then
        mode = getDebug() and "Single-player   /   Debug powers ready"
            or "Single-player   /   Normal mode"
    end
    if selected > 0 and PZTCatalog[selected].kind == "travel" and self.query == "" and not isMultiplayer() then
        mode = "Position   " .. math.floor(self.owner:getX()) .. ", " ..
            math.floor(self.owner:getY()) .. ", " .. math.floor(self.owner:getZ())
    end
    self:drawText(self.message or mode,gap,self.height-stride+5,0.56,0.87,0.79,1,font)
    self:drawText("v1.4.1",self.width-gap-measure("v1.4.1"),self.height-stride+5,0.66,0.74,0.79,1,font)
end

openPanel = function(player)
    PZTCharacter.load()
    local core = getCore()
    local prefs = A.preferences(player)
    local width, height = layout(core, prefs)
    local dx = core:getScreenWidth()-width
    local dy = core:getScreenHeight()-height
    local x = math.max(0, math.min(dx, lastX or math.floor(dx/2)))
    local y = math.max(0, math.min(dy, lastY or math.floor(dy/2)))
    panel = Panel:new(x, y, width, height)
    panel.owner = player
    panel.changedAt = getTimestampMs()
    panel.prefs = prefs
    panel.moveWithMouse = true
    panel.backgroundColor = color(0.048,0.067,0.082)
    panel.backgroundColor.a = PZTSettings.value(prefs,"Opacity")/100
    panel:initialise()
    panel:addToUIManager()
end

local function onKeyPressed(key)
    if key ~= Keyboard.KEY_F6 and key ~= Keyboard.KEY_F7 and key ~= Keyboard.KEY_F8
            and key ~= Keyboard.KEY_F9 then return end
    local player = playerNow()
    if not player then return end
    local wanted = PZTSettings.value(A.preferences(player),"Key")
    local browser = PZTItemBrowser.current()
    if isKeyDown(Keyboard.KEY_LCONTROL) and key == Keyboard.KEY_F9 then
        if browser then return browser:close() end
        if not PZTItems.allowed(player) then return end
        closePanel()
        return PZTItemBrowser.open(player,openPanel)
    end
    if isKeyDown(Keyboard.KEY_LCONTROL) and (key == Keyboard.KEY_F7 or key == Keyboard.KEY_F8) then
        if browser then browser:close() end
        if not panel then openPanel(player) end
        panel:selectTab(panel.tabs[key == Keyboard.KEY_F7 and 0 or activeTab])
        return
    end
    if key ~= Keyboard["KEY_" .. wanted] and not
            (key == Keyboard.KEY_F6 and isKeyDown(Keyboard.KEY_LCONTROL)) then return end
    if browser then return browser:back() end
    if panel then return closePanel() end
    openPanel(player)
end

Events.OnKeyPressed.Add(onKeyPressed)
Events.OnPlayerDeath.Add(function(player)
    if panel and panel.owner == player then closePanel() end
end)
Events.OnMainMenuEnter.Add(function()
    closePanel()
    selected, lastX, lastY = 1, nil, nil
end)

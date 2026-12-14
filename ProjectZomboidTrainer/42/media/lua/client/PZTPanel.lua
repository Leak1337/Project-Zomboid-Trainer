require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISTextEntryBox"
require "PZT/Actions"

local Panel = ISPanel:derive("PZTPanel")
local A = PZTActions
local panel, lastX, lastY
local selected = 1
local size = 7
local font = UIFont.Small
local metrics = getTextManager()
local function measure(s) return metrics:MeasureStringX(font, s) end
local gap = 16
local stride = math.max(43, metrics:getFontHeight(font) + 22)
local nav = math.max(136, measure("Favorites") + 32)
local pinWidth = math.max(64, measure("Unpin") + 18)
local actionWidth = math.max(116, measure("Unavailable") + 22)
local top = stride + 32
local first = nav + gap * 2

local function color(r,g,b) return {r=r, g=g, b=b, a=1} end
local dark = color(0.06,0.085,0.105)
local stripe = color(0.10,0.135,0.16)
local neutral = color(0.16,0.21,0.25)
local teal = color(0.055,0.38,0.32)
local amber = color(0.58,0.31,0.09)
local hover = color(0.17,0.42,0.43)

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
    self.message = nil
end

function Panel:filter()
    local query = string.lower(self.search:getText())
    if self.query == query then return end
    self.query = query
    self:resetFeedback()
    local results = {}
    for i, category in ipairs(PZTCatalog) do
        for _, row in ipairs(category.rows) do
            local match = query ~= "" and string.find(row.search, query, 1, true)
            if match or (query == "" and (selected == i or
                    (selected == 0 and self.prefs.pins[row[1]]))) then
                table.insert(results, row)
            end
        end
    end
    self.results = results
    self.pages = math.max(1, math.ceil(#results / size))
    self.page = math.min(self.page, self.pages)
end

function Panel:selectTab(b)
    selected = b.index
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
    local row = b.row
    if not row then return end
    local pins = self.prefs.pins
    pins[row[1]] = not pins[row[1]] or nil
    self.query = nil
    self:filter()
end

function Panel:activate(b)
    local player = playerNow()
    if player ~= self.owner then return closePanel() end
    local row = b.row
    if not row or not b.enable then return end
    local now = getTimestampMs()
    local confirmed = self.pending == row and now < self.untilTime
    self:resetFeedback()
    local ok, message, result = pcall(A.execute, player, row, confirmed)
    if not ok then
        A.report("execute/" .. row[1], message)
        message = "Action failed. See console.txt for details."
    elseif result == "close" then
        return closePanel()
    elseif result == "confirm" then
        self.pending = row
    end
    self.message = message
    self.untilTime = now + 4500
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
    button(self, right-actionWidth, gap, actionWidth, "F6   Close", closePanel)
    self.tabs[0] = button(self, gap, top, nav, "Favorites", Panel.selectTab, 0)
    for i, category in ipairs(PZTCatalog) do
        self.tabs[i] = button(self, gap, top+i*stride, nav, category.name, Panel.selectTab, i)
    end
    for i=1,size do
        local y = top + (i-1)*stride
        self.rows[i] = {
            pin = button(self, right-pinWidth, y, pinWidth, "Pin", Panel.pin),
            action = button(self, right-pinWidth-actionWidth-8, y, actionWidth, "", Panel.activate),
        }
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
        pin:setVisible(row ~= nil)
    end
    if not row then return end
    local y = top+(i-1)*stride
    self:drawRect(first,y,self.width-first-gap,stride-8,1,stripe.r,stripe.g,stripe.b)
    local option, state, hint = A.resolve(self.owner, row)
    if self.pending == row and not option then self:resetFeedback() end
    local active = state == "ON"
    if active then self:drawRect(first,y,3,stride-8,1,0.18,0.84,0.68) end
    self:drawText(row[2],first+12,y+(stride-8-metrics:getFontHeight(font))/2,0.93,0.96,0.98,1,font)
    local pending = self.pending == row and option ~= nil
    style(action, pending and "Confirm" or state, option ~= nil,
        pending and amber or active and teal or neutral)
    action.tooltip = hint
    local pinned = self.prefs.pins[row[1]]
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
    self:drawRect(0,0,self.width,3,1,0.16,0.78,0.63)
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
    if paging then label = label .. "    /    Page " .. self.page .. " of " .. self.pages end
    self:drawText(label,first+10,top+stride*size+8,0.71,0.79,0.83,1,font)
    local mode = isMultiplayer() and "Multiplayer   /   Server permissions apply" or "Single-player"
    if selected == #PZTCatalog and self.query == "" and not isMultiplayer() then
        mode = "Position   " .. math.floor(self.owner:getX()) .. ", " ..
            math.floor(self.owner:getY()) .. ", " .. math.floor(self.owner:getZ())
    end
    self:drawText(self.message or mode,gap,self.height-stride+5,0.56,0.87,0.79,1,font)
    self:drawText("v1.0.1",self.width-gap-measure("v1.0.1"),self.height-stride+5,0.66,0.74,0.79,1,font)
end

local function onKeyPressed(key)
    if key ~= Keyboard.KEY_F6 then return end
    if panel then return closePanel() end
    local player = playerNow()
    if not player then return end
    local core = getCore()
    local width = math.max(690, first+measure("Return to Previous Position")+actionWidth+pinWidth+64)
    local height = top + (#PZTCatalog+2)*stride
    local dx = core:getScreenWidth()-width
    local dy = core:getScreenHeight()-height
    local x = math.max(0, math.min(dx, lastX or math.floor(dx/2)))
    local y = math.max(0, math.min(dy, lastY or math.floor(dy/2)))
    panel = Panel:new(x, y, width, height)
    panel.owner = player
    panel.prefs = A.preferences(player)
    panel.moveWithMouse = true
    panel.backgroundColor = color(0.048,0.067,0.082)
    panel:initialise()
    panel:addToUIManager()
end

Events.OnKeyPressed.Add(onKeyPressed)
Events.OnPlayerDeath.Add(closePanel)

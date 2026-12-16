require "ISUI/ISCollapsableWindow"

-- Build 42.22.2 fails while creating the debug window's icon tab. Host
-- the game's searchable overview separately without changing any globals.
PZTRecipes = {}
local current

local function close()
    if not current then return end
    current.overview.entryBox:unfocus()
    current:removeFromUIManager()
    current = nil
end

local function search(box)
    local panel = box.target
    local needle = string.lower(box:getInternalText())
    local list = panel.list
    list:clear()
    list:setYScroll(0)
    for _,item in ipairs(panel.sourceRows) do
        if string.find(item.search,needle,1,true) then list:addItem(item.name,item) end
    end
    panel:onRecipeListSelected(list.items[1] and list.items[1].item)
end

function PZTRecipes.open(player)
    if isMultiplayer() or isClient() or player ~= getSpecificPlayer(0) or player:isDead() then return end
    close()
    local sw,sh = getCore():getScreenWidth(),getCore():getScreenHeight()
    local w,h = math.min(1000,sw-24),math.min(720,sh-24)
    local frame = ISCollapsableWindow:new(math.floor((sw-w)/2),math.floor((sh-h)/2),w,h)
    frame.title = "Recipe Browser"
    frame.close = close
    frame:setResizable(false)
    frame:initialise()
    frame:instantiate()
    local top = frame:titleBarHeight()
    local panel = ISCraftRecipeOverviewPanel:new(0,top,w,h-top,player)
    panel:initialise()
    frame:addChild(panel)
    panel:onResize(w,h-top)
    panel.sourceRows = {}
    for _,row in ipairs(panel.list.items) do
        local item = row.item
        item.search = string.lower(item.name .. " " .. item.recipe:getName() .. " " .. tostring(item.fulltype))
        table.insert(panel.sourceRows,item)
    end
    panel.entryBox.onTextChange = search
    frame.overview, frame.pztOwner = panel, player
    frame:addToUIManager()
    current = frame
    return frame
end

Events.OnMainMenuEnter.Add(close)
Events.OnPlayerDeath.Add(function(player)
    if current and current.pztOwner == player then close() end
end)

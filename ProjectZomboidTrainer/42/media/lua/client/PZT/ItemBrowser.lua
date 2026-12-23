require "PZT/Sort"
require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISTextEntryBox"
require "ISUI/ISComboBox"
require "ISUI/ISScrollingListBox"
require "PZT/Items"

PZTItemBrowser = ISPanel:derive("PZTItemBrowser")
local Browser, Items = PZTItemBrowser, PZTItems
local window
local font = UIFont.Small
local metrics = getTextManager()
local line = metrics:getFontHeight(font)
local control = math.max(32,line+10)
local perPage = 60
local teal = {r=0.05,g=0.38,b=0.32,a=1}
local grey = {r=0.12,g=0.17,b=0.20,a=1}
local amber = {r=0.55,g=0.28,b=0.08,a=1}

local function fit(text,width)
    if metrics:MeasureStringX(font,text) <= width then return text end
    local lo,hi = 0,#text
    while lo < hi do
        local mid = math.ceil((lo+hi)/2)
        if metrics:MeasureStringX(font,string.sub(text,1,mid) .. "...") <= width then
            lo = mid
        else hi = mid-1 end
    end
    return string.sub(text,1,lo) .. "..."
end

local function attach(parent,element)
    element:initialise()
    parent:addChild(element)
    return element
end

local function button(parent,x,y,w,title,fn,value)
    local b = attach(parent,ISButton:new(x,y,w,control,title,parent,fn))
    b.value = value
    return b
end

local function style(b,title,enabled,color)
    if title ~= b.title then b:setTitle(title) end
    if b.enable ~= enabled then
        b.backgroundColor = {r=0.12,g=0.17,b=0.20,a=1}
        b:setEnable(enabled)
    end
    b.backgroundColor = enabled and color or grey
end

local function combo(parent,x,y,w,title)
    local c = attach(parent,ISComboBox:new(x,y,w,control,parent,nil))
    c:addOption(title)
    return c
end

local function fill(comboBox,keys)
    local sorted = {}
    for key in pairs(keys) do table.insert(sorted,key) end
    PZTSort(sorted)
    comboBox.values = {}
    for i,name in ipairs(sorted) do
        comboBox.values[i+1] = name
        comboBox:addOption(fit(name,comboBox.width-32))
    end
end

local function drawIcon(ui,entry,x,y,side)
    local texture = Items.texture(entry)
    if texture then
        ui:drawTextureScaledAspect2(texture,x,y,side,side,1,1,1,1)
    else
        ui:drawRect(x,y,side,side,1,0.12,0.21,0.23)
        ui:drawTextCentre("?",x+side/2,y+(side-line)/2,0.6,0.8,0.8,1,font)
    end
end

local function drawItem(list,y,item,alt)
    local h = list.itemheight
    local screenY = y+list:getYScroll()
    if screenY+h < 0 or screenY > list.height then return y+h end
    local entry = item.item
    local selected = list.selected == item.index
    local bg = selected and teal or alt and grey
    if bg then list:drawRect(0,y,list.width,h-1,1,bg.r,bg.g,bg.b) end
    if list.data.favorites[entry.id] then list:drawRect(0,y+4,3,h-9,1,1,0.73,0.31) end
    drawIcon(list,entry,9,y+6,h-13)
    list:drawText(item.shortName,h+6,y+5,0.96,0.98,1,1,font)
    list:drawText(item.shortId,h+6,y+7+line,0.68,0.82,0.84,1,font)
    return y+h
end

function Browser:invalidate()
    self.pending = nil
    self.message = nil
end

function Browser:displayPage(page,keepId)
    self:invalidate()
    local list = self.list
    list:clear()
    list.smoothScrollTargetY, list.smoothScrollY = nil,nil
    list:setYScroll(0)
    self.pages = math.max(1,math.ceil(#self.results/perPage))
    self.page = math.max(1,math.min(page,self.pages))
    local first = (self.page-1)*perPage+1
    local width = list.width-list.itemheight-32
    for i=first,math.min(first+perPage-1,#self.results) do
        local entry = self.results[i]
        list:addItem(entry.name,entry,entry.name .. " / " .. entry.id)
        local item = list.items[#list.items]
        item.shortName, item.shortId = fit(entry.name,width),fit(entry.id,width)
        if entry.id == keepId then list.selected = #list.items end
    end
    if list.selected > 1 then list:ensureVisible(list.selected) end
    style(self.prev,"<",self.page>1,grey)
    style(self.next,">",self.page<self.pages,grey)
end

function Browser:filter(keep)
    local category,module = self.category.selected,self.module.selected
    self.query,self.cat,self.mod = self.search:getText(),category,module
    local cat,mod = self.category.values[category],self.module.values[module]
    local matches,ordered = Items.find(self.index,self.data,self.mode,self.query,cat,mod,self.previous)
    self.results = matches
    self.previous = self.mode == "All" and ordered and {category=cat,module=mod,query=self.query,rows=ordered} or nil
    self:displayPage(keep and self.page or 1,keep and self.selected and self.selected.id)
end

function Browser:changeMode(b)
    if not self.ready then return end
    self.mode = b.value
    self:filter(false)
end

function Browser:clearFilters()
    self.search:setText("")
    self.category.selected,self.module.selected = 1,1
    self.mode = "All"
    if self.ready then self:filter(false) end
end

function Browser:pageBy(b)
    if self.ready then self:displayPage(self.page+b.value) end
end

function Browser:moveSelection(direction)
    if not self.ready or #self.results == 0 then return end
    local list = self.list
    local row = list.selected+direction
    if row < 1 and self.page > 1 then
        self:displayPage(self.page-1)
        row = #list.items
    elseif row > #list.items and self.page < self.pages then
        self:displayPage(self.page+1)
        row = 1
    end
    list.selected = math.max(1,math.min(row,#list.items))
    list:ensureVisible(list.selected)
    self:invalidate()
end

function Browser:quantityBy(b)
    local n = b.value
    if n == "+" or n == "-" then
        n = math.max(1,math.min(Items.limit,(Items.quantity(self.amount:getText()) or 1)+(n=="+" and 1 or -1)))
    end
    self.amount:setText(tostring(n))
    self:invalidate()
end

function Browser:selectedEntry()
    local item = self.list.items[self.list.selected]
    if window ~= self or not item or item.item ~= self.selected or self.search:getText() ~= self.query
        or self.category.selected ~= self.cat or self.module.selected ~= self.mod
        or not Items.allowed(self.owner) then return nil end
    return item.item
end

function Browser:favorite()
    local entry = self:selectedEntry()
    if not entry then return end
    local stars = self.data.favorites
    stars[entry.id] = not stars[entry.id] or nil
    self:invalidate()
    if self.mode == "Favorites" then self:filter(true) end
end

function Browser:give()
    local entry = self:selectedEntry()
    local n = Items.quantity(self.amount:getText())
    if not entry or not n or n ~= self.lastQuantity then return self:invalidate() end
    local now = getTimestampMs()
    if self.lastAdd and now-self.lastAdd < 350 then return end
    if n > 10 and (not self.pending or self.pending.entry ~= entry or self.pending.n ~= n
            or now >= self.pending.expires) then
        self.pending = {entry=entry,n=n,expires=now+4500}
        self.message = "Click again to add " .. n .. " items."
        return
    end
    self.lastAdd = now
    self.pending = nil
    local count = Items.spawn(self.owner,entry,n)
    self.capacityAt = nil
    if count > 0 and self.mode == "Recent" then
        self.page = 1
        self:filter(true)
    end
    self.message = "Added " .. count .. "/" .. n .. "  " .. entry.name
    if count ~= n then self.message = "Added " .. count .. "/" .. n .. ". Check console.txt." end
end

function Browser:createChildren()
    ISPanel.createChildren(self)
    self.mode = "All"
    local w,h = self.width,self.height
    local side = math.floor(math.max(270,w*0.32))
    local x = w-side-16
    self.right,self.side = x,side
    local filtersY = control+26
    local top = filtersY+control+14
    self.top = top
    local y = h-control-14
    self.tabs = {}
    local tx = math.floor(w*0.26)
    local step = math.floor((w-tx-130)/3)
    for i,mode in ipairs({"All","Favorites","Recent"}) do
        self.tabs[i] = button(self,tx+(i-1)*step,12,step-6,mode,Browser.changeMode,mode)
    end
    button(self,w-124,12,108,"Back",Browser.back)
    self.search = attach(self,ISTextEntryBox:new("",16,filtersY,x-30,control))
    self.search:setMaxTextLength(96)
    self.search:setPlaceholderText("Search by name, ID, category or module")
    self.search.onPressUp = function() self:moveSelection(-1) end
    self.search.onPressDown = function() self:moveSelection(1) end
    self.search:setClearButton(true)
    local half = math.floor((side-8)/2)
    self.category = combo(self,x,filtersY,half,"All categories")
    self.module = combo(self,x+half+8,filtersY,half,"All modules")
    self.list = attach(self,ISScrollingListBox:new(16,top,x-30,y-top-10))
    self.list.itemheight = math.max(48,line*2+14)
    self.list.data = self.data
    self.list.doDrawItem = drawItem
    self.list.render = function(list)
        ISScrollingListBox.render(list)
        if list.emptyText then
            list:drawTextCentre(list.emptyText,list.width/2,36,0.78,0.86,0.88,1,font)
        end
    end
    self.list.drawBorder = true
    self.prev = button(self,16,y,40,"<",Browser.pageBy,-1)
    self.next = button(self,62,y,40,">",Browser.pageBy,1)
    button(self,x-104,y,90,"Reset",Browser.clearFilters)
    self.add = button(self,x,y,side,"Add to inventory",Browser.give)
    self.add.tooltip = "Add 1 to 100 items. Quantities above 10 need a second click."
    self.add:setEnable(false)
    local presetsY = y-control-8
    local unit = math.floor((side+6)/4)
    for i,n in ipairs({1,5,10,25}) do
        button(self,x+(i-1)*unit,presetsY,unit-6,"x"..n,Browser.quantityBy,n)
    end
    local qtyY = presetsY-control-8
    button(self,x,qtyY,44,"-",Browser.quantityBy,"-")
    self.amount = attach(self,ISTextEntryBox:new("1",x+50,qtyY,side-100,control))
    self.amount:setOnlyNumbers(true)
    self.amount:setMaxTextLength(3)
    self.amount:setText("1")
    button(self,w-60,qtyY,44,"+",Browser.quantityBy,"+")
    self.star = button(self,x,qtyY-control-10,side,"Favorite",Browser.favorite)
    self.star:setEnable(false)
    self.previewBottom = qtyY-control-10
end

local function loadEstimate(player)
    if player:isUnlimitedCarry() then return "Unlimited carry",false end
    return player:getInventory():getCapacityWeight(), player:getMaxWeight()
end

local function rounded(value)
    return math.floor(value*100+0.5)/100
end

function Browser:capacity(n)
    local now = getTimestampMs()
    if not self.capacityAt or now >= self.capacityAt then
        self.capacityAt = now+500
        local ok,load,limit = pcall(loadEstimate,self.owner)
        self.load = ok and load or nil
        self.limit = ok and limit or nil
    end
    if self.load == "Unlimited carry" then return self.load,false end
    if type(self.load) ~= "number" or type(self.limit) ~= "number" or not self.weight or not n then
        return "Quantity  1 - " .. Items.limit,false
    end
    local projected = self.load+self.weight*n
    return "Load ~" .. rounded(projected) .. " / " .. self.limit,projected > self.limit
end

function Browser:preview(entry,n)
    local x,side,y = self.right,self.side,self.top
    self:drawRect(x,y,side,self.previewBottom-y-6,1,0.085,0.12,0.14)
    if not entry then
        self:drawTextCentre("Select an item",x+side/2,y+50,0.68,0.78,0.8,1,font)
        return
    end
    local spacing = math.max(line+1,math.min(line+5,math.floor((self.previewBottom-y-44)/6)))
    local iconSize = math.min(88,math.max(16,self.previewBottom-y-6*spacing-24))
    drawIcon(self,entry,x+(side-iconSize)/2,y+8,iconSize)
    y = y+iconSize+17
    local weight = self.weight
    local weightText = weight and ("Weight " .. rounded(weight) .. (n and ("   /   Total ~" .. rounded(weight*n)) or "")) or "Weight unknown"
    local loadText,over = self:capacity(n)
    local lines = {entry.name,entry.id,entry.category .. "  /  " .. entry.module,weightText,
        loadText,not n and "Enter a whole number from 1 to 100." or self.message or (over and "Over carry capacity" or "")}
    for i,text in ipairs(lines) do
        local bright = i == 1 or i == 6
        local warning = i == 5 and over
        self:drawTextCentre(fit(text,side-14),x+side/2,y,warning and 1 or bright and 0.9 or 0.66,
            warning and 0.71 or bright and 0.98 or 0.8,warning and 0.33 or 0.85,1,font)
        y = y+spacing
    end
end

function Browser:prerender()
    if not Items.allowed(self.owner) then return self:close() end
    ISPanel.prerender(self)
    self:drawRect(0,0,self.width,3,1,0.18,0.8,0.65)
    local titleFont = metrics:MeasureStringX(UIFont.Medium,"Item Spawner") < self.width*0.26-20 and UIFont.Medium or font
    self:drawText("Item Spawner",16,17,1,1,1,1,titleFont)
    if not self.ready then
        Items.advance(self.index)
        if not self.index.ready then
            self:drawText("Indexing " .. self.index.cursor .. " / " .. self.index.total,110,self.height-control-9,0.7,0.9,0.85,1,font)
            return
        end
        fill(self.category,self.index.categories)
        fill(self.module,self.index.modules)
        self.ready = true
    end
    if self.search:getText() ~= self.query or self.category.selected ~= self.cat or self.module.selected ~= self.mod then
        self:filter(false)
    end
    for _,tab in ipairs(self.tabs) do tab.backgroundColor = self.mode == tab.value and teal or grey end
    local item = self.list.items[self.list.selected]
    local entry = item and item.item
    local n = Items.quantity(self.amount:getText())
    if self.lastQuantity ~= n then
        self.lastQuantity = n
        self:invalidate()
    end
    if self.selected ~= entry then
        self:invalidate()
        self.selected = entry
        self.weight = nil
        if entry then
            local ok, weight = pcall(function() return entry.script:getActualWeight() end)
            if ok and type(weight) == "number" then self.weight = weight end
        end
    end
    if self.pending and (n ~= self.pending.n or getTimestampMs() >= self.pending.expires) then self:invalidate() end
    local starred = entry and self.data.favorites[entry.id]
    style(self.star,starred and "Remove favorite" or "Add favorite",entry ~= nil,starred and teal or grey)
    local action = self.pending and ("Confirm x" .. n) or ("Add to inventory" .. (n and ("  x" .. n) or ""))
    style(self.add,action,entry ~= nil and n ~= nil,self.pending and amber or teal)
    self:preview(entry,n)
    if not entry then
        local msg = self.mode == "All" and "No matches" or ("No items in " .. self.mode)
        self.list.emptyText = msg .. "   /   Reset filters"
    else self.list.emptyText = nil end
    local label = #self.results .. (#self.results == 1 and " item" or " items") .. "   /   " .. self.page .. " of " .. self.pages
    self:drawText(fit(label,self.right-222),112,self.height-control-9,0.65,0.86,0.82,1,font)
end

function Browser:isKeyConsumed(key)
    return key == Keyboard.KEY_ESCAPE
end

function Browser:onKeyRelease(key)
    if key ~= Keyboard.KEY_ESCAPE then return end
    if self.category.expanded or self.module.expanded then
        self.category:onMouseDownOutside()
        self.module:onMouseDownOutside()
    elseif self.pending then self:invalidate()
    else self:close() end
end

function Browser:close()
    if window ~= self then return end
    self.category:onMouseDownOutside()
    self.module:onMouseDownOutside()
    self.search:unfocus()
    self.amount:unfocus()
    self:removeFromUIManager()
    window = nil
end

function Browser:back()
    self:close()
    if Items.allowed(self.owner) then self.returnToPanel(self.owner) end
end

function Browser.current() return window end

function Browser.open(player,returnToPanel)
    if window or not Items.allowed(player) then return end
    local core = getCore()
    local sw,sh = core:getScreenWidth(),core:getScreenHeight()
    local width,height = math.min(1040,sw-24),math.min(710,sh-24)
    local ui = Browser:new(math.floor((sw-width)/2),math.floor((sh-height)/2),width,height)
    ui.owner,ui.returnToPanel = player,returnToPanel
    ui.index,ui.data = Items.index(),Items.storage(player)
    ui.backgroundColor = {r=0.045,g=0.065,b=0.085,a=0.99}
    ui.moveWithMouse = true
    ui:setWantKeyEvents(true)
    ui:initialise()
    ui:addToUIManager()
    window = ui
    ui.search:focus()
end

local function closeBrowser()
    if window then window:close() end
end
Events.OnPlayerDeath.Add(function(player)
    if window and window.owner == player then closeBrowser() end
end)
Events.OnMainMenuEnter.Add(closeBrowser)

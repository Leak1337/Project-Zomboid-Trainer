return function(player)
    Keyboard.KEY_ESCAPE = 1
    function ISPanel:setWantKeyEvents(enabled) self.wantKeys = enabled end
    package.loaded["ISUI/ISComboBox"] = true
    package.loaded["ISUI/ISScrollingListBox"] = true
    ISComboBox = ISPanel:derive("Combo")
    function ISComboBox:onMouseDownOutside() self.expanded = false end
    function ISComboBox:addOption(text)
        self.options = self.options or {}
        table.insert(self.options,text)
        self.selected = self.selected or 1
    end
    ISScrollingListBox = ISPanel:derive("List")
    function ISScrollingListBox:clear() self.items,self.selected = {},1 end
    function ISScrollingListBox:addItem(name,item)
        table.insert(self.items,{item=item,index=#self.items+1})
    end
    function ISScrollingListBox:getYScroll() return 0 end
    function ISScrollingListBox:setYScroll() end
    function ISScrollingListBox:ensureVisible() end
    function ISScrollingListBox:render() end
    local items = {}
    function items:size() return #self end
    function items:get(i) return self[i+1] end
    function getAllItems() return items end
    function getTextOrNull(key) if key == "IGUI_ItemCat_Food" then return "Food" end end
    function tryGetTexture(key) if key == "Item_Apple" then return "Apple icon" end end
    local proto = {}
    function proto:getObsolete() return self.old end
    function proto:isHidden() return self.hidden end
    function proto:getDisplayName() return self.name end
    function proto:getDisplayCategory() return self.cat end
    function proto:getFullName() return self.module .. "." .. self.id end
    function proto:getModuleName() return self.module end
    function proto:getActualWeight() return 0.25 end
    function proto:getIcon() return self.id end
    function proto:getIconsForTexture() end
    function proto:getNormalTexture() end
    local function add(module,id,name,cat)
        local entry = setmetatable({module=module,id=id,name=name,cat=cat},{__index=proto})
        table.insert(items,entry)
        return entry
    end
    add("Base","Apple","Apple","Food")
    add("Extra","Green","Apple","Food")
    add("Base","Pie","Apple Pie","Food")
    add("Base","Apple","Duplicate","Food")
    add("Base","Hidden","Hidden").hidden = true
    add("Base","Old","Old").old = true
    add("Base","Broken","Broken").getDisplayName = function() error("Bad definition") end
    for i=1,5000 do add("Extra","Test"..i,"Test ["..i.."]","Supplies") end
    items[#items].name = string.rep("Long item ",25)
    local inventory,created = {},0
    function player:getInventory() return inventory end
    function player:isUnlimitedCarry() return self.unlimited end
    function player:getMaxWeight() return 12 end
    function inventory:getCapacityWeight() return 10 end
    function inventory:AddItem(item)
        if self.limit and #self >= self.limit then return nil end
        table.insert(self,item)
        return item
    end
    function instanceItem(id)
        created = created+1
        return {id=id,getType=function() return "Item" end}
    end
    return function(ui,draw,advance)
        assert(ui == PZTItemBrowser.current())
        local descending = {}
        for i=1,6001 do descending[i]=6002-i end
        PZTSort(descending)
        PZTSort(descending)
        for i=1,6001 do assert(descending[i]==i) end
        draw()
        assert(not ui.ready and not ui.add.enable)
        for i=1,30 do draw() end
        assert(ui.ready and #ui.results==5003 and ui.index.errors == 1)
        assert(#ui.list.items==60 and ui.pages==84)
        local seen = {}
        for i,entry in ipairs(ui.results) do
            assert(not seen[entry.id] and ui.index.byId[entry.id] == entry)
            seen[entry.id] = true
            local prev = ui.results[i-1]
            if prev then
                assert(prev.lower < entry.lower or (prev.lower == entry.lower and prev.id < entry.id))
            end
        end
        ui.list.selected = 60
        ui.search:onPressDown()
        draw()
        assert(ui.page == 2 and ui.list.selected == 1)
        ui.search:onPressUp()
        draw()
        assert(ui.page == 1 and ui.list.selected == 60)
        ui.category.expanded = true
        ui:onKeyRelease(Keyboard.KEY_ESCAPE)
        assert(not ui.category.expanded and ui.wantKeys)
        ui.next:click()
        draw()
        assert(ui.page == 2)
        ui.prev:click()
        draw()
        local function query(q) ui.search:setText(q) draw() end
        for _,q in ipairs({"t","te","test","test [","test [22","test [222]","test","te","apple","apple food"}) do
            query(q)
            local fresh = PZTItems.find(ui.index,ui.data,"All",q)
            assert(#fresh==#ui.results)
            for i,entry in ipairs(fresh) do assert(entry == ui.results[i]) end
        end
        query("Long item")
        assert(#ui.results==1 and #ui.list.items[1].shortName < #ui.selected.name)
        query("apple")
        assert(#ui.results==3 and ui.selected.id=="Base.Apple")
        assert(PZTItems.texture(ui.selected)=="Apple icon" and ui.weight==0.25)
        local label,over = ui:capacity(8)
        assert(not over and label=="Load ~12 / 12")
        label,over = ui:capacity(9)
        assert(over and label=="Load ~12.25 / 12")
        player.unlimited=true
        advance(600)
        assert(ui:capacity(99)=="Unlimited carry")
        player.unlimited=false
        advance(600)
        ui.list:doDrawItem(0,ui.list.items[1],false)
        ui.list:doDrawItem(50,ui.list.items[2],true)
        ui.star:click()
        assert(ui.data.favorites["Base.Apple"])
        ui.module.selected=3
        draw()
        assert(#ui.results==1 and ui.selected.id=="Extra.Green")
        ui.category.selected=3
        draw()
        assert(#ui.results==0 and not ui.add.enable)
        ui.list:render()
        ui:clearFilters()
        query("EXTRA   apple")
        assert(#ui.results==1 and ui.selected.id=="Extra.Green")
        query("test [333]")
        assert(#ui.results==1 and ui.selected.id=="Extra.Test333")
        query("Base.Apple")
        assert(#ui.results==1 and created==0)
        for _,raw in ipairs({"", "0", "-1", "101", "1.5", "1e2","5x"}) do
            ui.amount:setText(raw)
            draw()
            assert(not ui.add.enable)
            ui:give()
            assert(#inventory==0)
        end
        ui.amount:setText("25")
        draw()
        ui.add:click()
        assert(ui.pending and #inventory==0)
        ui:onKeyRelease(Keyboard.KEY_ESCAPE)
        assert(not ui.pending and PZTItemBrowser.current()==ui)
        ui.add:click()
        advance(4501)
        draw()
        assert(not ui.pending)
        ui.add:click()
        ui.search:setText("Extra.Green")
        ui:give()
        draw()
        assert(not ui.pending and #inventory==0)
        ui.add:click()
        ui.amount:setText("1")
        ui.add:click()
        assert(#inventory==0)
        ui.amount:setText("12")
        draw()
        assert(not ui.pending)
        ui.add:click()
        ui.add:click()
        assert(#inventory==12 and inventory[1]~=inventory[2] and inventory[1].id=="Extra.Green")
        ui.add:click()
        assert(#inventory==12)
        advance(400)
        ui:clearFilters()
        ui.tabs[2]:click()
        draw()
        assert(#ui.results==1 and ui.selected.id=="Base.Apple")
        inventory.limit=14
        ui.amount:setText("5")
        draw()
        ui.add:click()
        assert(#inventory==14 and ui.message:find("2/5",1,true))
        ui.tabs[3]:click()
        draw()
        assert(#ui.results==2 and ui.selected.id=="Base.Apple")
        assert(ui.results[2].id=="Extra.Green")
        inventory.limit=nil
        for i=1,27 do assert(PZTItems.spawn(player,ui.index.all[i],1)==1) end
        assert(#ui.data.recent==24 and ui.data.recent[1]==ui.index.all[27].id)
        assert(PZTItems.spawn(player,ui.index.all[27],1)==1 and #ui.data.recent==24)
        assert(PZTItems.spawn(player,{id="Base.Apple"},1)==0)
        assert(PZTItems.spawn(player,ui.selected,101)==0)
        player.dead=true
        assert(PZTItems.spawn(player,ui.selected,1)==0)
        player.dead=false
        print("Item browser passed: 5,003 items, paging, filters, preview, quantity, favorites and partial adds")
    end
end

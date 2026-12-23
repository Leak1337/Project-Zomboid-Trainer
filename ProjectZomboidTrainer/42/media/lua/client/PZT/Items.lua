require "PZT/Sort"
-- Build a session index from script definitions. Create inventory objects only on Add.
PZTItems = {}
local Items = PZTItems
local cache
Items.limit = 100
Items.historySize = 24

function Items.reset()
    cache = nil
end
Events.OnMainMenuEnter.Add(Items.reset)

function Items.allowed(player)
    return player and not isMultiplayer() and not isClient()
        and player == getSpecificPlayer(0) and not player:isDead()
end

function Items.storage(player)
    local prefs = PZTActions.preferences(player)
    if type(prefs.items) ~= "table" then prefs.items = {} end
    local data = prefs.items
    if type(data.favorites) ~= "table" then data.favorites = {} end
    if type(data.recent) ~= "table" then data.recent = {} end
    return data
end

local function describe(item)
    if not item or item:getObsolete() or item:isHidden() then return end
    local id = item:getFullName()
    if not id or id == "" then return end
    local name = item:getDisplayName()
    if not name or name == "" then name = id end
    local module = item:getModuleName() or "Unknown"
    local key = item:getDisplayCategory()
    local category = key and (getTextOrNull("IGUI_ItemCat_" .. key) or key) or "Other"
    return {id=id, name=name, lower=string.lower(name), lowerId=string.lower(id), script=item, module=module, category=category,
        search=string.lower(name .. " " .. id .. " " .. module .. " " .. category .. " " .. (key or ""))}
end

function Items.index()
    if not cache then
        local scripts = getAllItems()
        cache = {scripts=scripts,total=scripts:size(),cursor=0,all={},byId={},categories={},modules={},errors=0}
    end
    return cache
end

local function less(a,b)
    if a.lower == b.lower then return a.id < b.id end
    return a.lower < b.lower
end

function Items.advance(index)
    if index.ready then return end
    local last = math.min(index.total,index.cursor+200)
    while index.cursor < last do
        local item = index.scripts:get(index.cursor)
        index.cursor = index.cursor+1
        local ok, entry = pcall(describe,item)
        if not ok then
            index.errors = index.errors+1
            PZTActions.report("itemIndex",entry)
        elseif entry and not index.byId[entry.id] then
            index.byId[entry.id] = entry
            table.insert(index.all,entry)
            index.categories[entry.category] = true
            index.modules[entry.module] = true
        end
    end
    if index.cursor == index.total then
        PZTSort(index.all,less)
        index.ready = true
        index.scripts = nil
    end
end

local function words(text)
    local terms, start = {},1
    while start <= #text do
        local pos = string.find(text," ",start,true) or (#text+1)
        if pos > start then table.insert(terms,string.sub(text,start,pos-1)) end
        start = pos+1
    end
    return terms
end

local function matches(entry,terms)
    for _, word in ipairs(terms) do
        if not string.find(entry.search,word,1,true) then return false end
    end
    return true
end

function Items.find(index, data, mode, text, category, module, previous)
    local terms = words(string.lower(text))
    local source = index.all
    if mode == "Recent" then
        source = {}
        local seen = {}
        for i=1,Items.historySize do
            local id = data.recent[i]
            if id and index.byId[id] and not seen[id] then
                table.insert(source,index.byId[id])
                seen[id] = true
            end
        end
    end
    if mode == "All" and #terms == 0 and not category and not module then return source end
    if mode == "All" and previous and previous.category == category and previous.module == module
        and #previous.query > 0 and #text > #previous.query and string.sub(text,1,#previous.query) == previous.query then
        source = previous.rows
    end
    local results, starts, rest, ordered = {},{},{},{}
    local query = table.concat(terms," ")
    for _, entry in ipairs(source) do
        if (mode ~= "Favorites" or data.favorites[entry.id])
            and (not category or entry.category == category)
            and (not module or entry.module == module) and matches(entry,terms) then
            if mode == "All" then ordered[#ordered+1] = entry end
            if mode ~= "Recent" and query ~= "" and
                (entry.lower == query or entry.lowerId == query) then
                table.insert(results,entry)
            elseif mode ~= "Recent" and query ~= "" and
                (string.find(entry.lower,query,1,true) == 1 or string.find(entry.lowerId,query,1,true) == 1) then
                table.insert(starts,entry)
            else
                table.insert(rest,entry)
            end
        end
    end
    -- Preserve alphabetic order for the next keystroke, independent of display ranking.
    if #results == 0 and #starts == 0 then return rest,ordered end
    for _,entry in ipairs(starts) do table.insert(results,entry) end
    for _,entry in ipairs(rest) do table.insert(results,entry) end
    return results,ordered
end

local function readIcon(script)
    local icons = script:getIconsForTexture()
    local icon = icons and not icons:isEmpty() and icons:get(0) or script:getIcon()
    return (icon and tryGetTexture("Item_" .. icon)) or script:getNormalTexture()
end

function Items.texture(entry)
    if entry.texture == nil then
        local ok, tex = pcall(readIcon,entry.script)
        entry.texture = ok and tex or false
    end
    return entry.texture
end

function Items.quantity(text)
    if text == "" or #text > 3 then return end
    for i=1,#text do
        if not string.find("0123456789",string.sub(text,i,i),1,true) then return end
    end
    local n = tonumber(text)
    if n and n >= 1 and n <= Items.limit then return n end
end

local function remember(data,id)
    local recent = {id}
    for i=1,Items.historySize do
        local previous = data.recent[i]
        if type(previous) == "string" and previous ~= id and #recent < Items.historySize then
            table.insert(recent,previous)
        end
    end
    data.recent = recent
end

local function give(player,entry)
    if not Items.allowed(player) then return false end
    local item = instanceItem(entry.id)
    if not item then return false end
    if item:getType() == "CorpseAnimal" then item:createAndStoreDefaultDeadBody(nil) end
    local result = player:getInventory():AddItem(item)
    return result ~= nil and result ~= false
end

function Items.spawn(player,entry,quantity)
    if not Items.allowed(player) or not cache or not cache.ready or not entry
        or cache.byId[entry.id] ~= entry or type(quantity) ~= "number"
        or not (quantity >= 1 and quantity <= Items.limit and math.floor(quantity) == quantity) then
        return 0
    end
    local added = 0
    for i=1,quantity do
        local ok, result = pcall(give,player,entry)
        if not ok or not result then
            PZTActions.report("item/" .. entry.id,ok and "Inventory rejected item" or result)
            break
        end
        added = added+1
    end
    if added > 0 then remember(Items.storage(player),entry.id) end
    return added
end

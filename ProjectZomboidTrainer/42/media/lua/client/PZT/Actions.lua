require "PZT/Catalog"
require "PZT/Settings"
require "PZT/Survival"
require "PZT/Health"
require "PZT/Character"
require "PZT/ItemBrowser"

PZTActions = {}
local A = PZTActions
local session = { pins = {} }
local reported = {}
local retryAt = {}

function A.report(id, reason)
    if reported[id] then return end
    reported[id] = true
    print("[PZT] " .. id .. ": " .. tostring(reason))
end

function A.preferences(player)
    if isMultiplayer() then return session end
    local data = player:getModData()
    if type(data.PZT_v1) ~= "table" then data.PZT_v1 = {} end
    local prefs = data.PZT_v1
    if type(prefs.pins) ~= "table" then prefs.pins = {} end
    if type(prefs.places) ~= "table" then prefs.places = {} end
    return prefs
end

local function finite(n)
    return type(n) == "number" and n == n and n - n == 0
end

local function validPlace(place)
    return type(place) == "table" and finite(place.x) and finite(place.y) and finite(place.z)
end

local function position(p)
    return { x = p:getX(), y = p:getY(), z = p:getZ() }
end

local function coords(pos)
    return math.floor(pos.x) .. ", " .. math.floor(pos.y) .. ", " .. math.floor(pos.z)
end

local function show(window)
    window:initialise()
    window:addToUIManager()
end

local function editor(row)
    if row[1] == "Vehicles" then
        return ISSpawnVehicleUI and function(player)
            local core = getCore()
            show(ISSpawnVehicleUI:new(math.max(1, (core:getScreenWidth()-500)/2),
                math.max(1, (core:getScreenHeight()-500)/2), 500, 500, player))
        end
    elseif row[1] == "Horde" then
        return ISSpawnHordeUI and function(player)
            show(ISSpawnHordeUI:new(0, 0, player, player:getCurrentSquare()))
        end
    end
    local windows = { Character = ISPlayerStatsUI,
        Climate = ClimateControlDebug, Recipes = ISCraftRecipeDbgWindow }
    local window = windows[row[1]]
    if window and window.OnOpenPanel then
        return function() window.OnOpenPanel() end
    end
end

local function power(player, row)
    local list = ISAdminPowerUI and ISAdminPowerUI.OptionById
    local option = list and list[row[1]]
    if not option or type(option.getValue) ~= "function" or type(option.setValue) ~= "function" then
        return nil, "Unavailable", "Missing power definition or callback."
    end
    if isMultiplayer() then
        local role = player:getRole()
        if not isClient() or not role or not option.capability or
                not role:hasCapability(option.capability) then
            return nil, "Locked", "The server must grant this power to your role."
        end
    end
    local value = option.getValue({ player = player })
    return option, value and "ON" or "OFF", option.tooltip
end

local resetIds = {}
for _, category in ipairs(PZTCatalog) do
    if category.kind == "stat" then
        for _, item in ipairs(category.rows) do
            if item[1] ~= "RestoreAll" then table.insert(resetIds, item[1]) end
        end
    end
end

local function resolve(player, row)
    if row.kind == "active" then
        return true, "Disable", "Turn off all active powers available to your role, including powers enabled outside the trainer."
    end
    if row.kind == "setting" then return PZTSettings.resolve(A.preferences(player),row) end
    if row.kind == "power" then return power(player, row) end
    if isMultiplayer() then return nil, "Solo only", "Available in single-player." end
    if row.kind == "health" then return PZTHealth.resolve(player,row) end
    if row.kind == "character" then return PZTCharacter.resolve(player,row) end
    if row.kind == "speed" or row.kind == "lock" or row.kind == "weight" then
        return PZTSurvival.resolve(player,row)
    end
    if row.kind == "editor" then
        if row[1] == "Items" and PZTItems.allowed(player) then return true,"Open",row[3] end
        local launch = editor(row)
        if launch then return launch, "Open", row[3] end
    elseif row.kind == "stat" then
        if row[1] == "RestoreAll" then
            for _, id in ipairs(resetIds) do
                if not (CharacterStat and CharacterStat[id]) then
                    return nil, "Unavailable", "Missing stat: " .. id
                end
            end
            return true, "Apply", "Reset all six listed values to zero."
        end
        local stat = CharacterStat and CharacterStat[row[1]]
        if stat then return stat, "Apply", "One-time reset. Normal changes resume immediately." end
    elseif row.kind == "travel" then
        if player:getVehicle() then return nil, "On foot", "Exit the vehicle first." end
        local place = A.preferences(player).places[row[4]]
        if place ~= nil and not validPlace(place) then
            A.report(row[1], "Invalid saved coordinates")
            if row[3] == "save" then return true, "Replace", "Replace unreadable location." end
            return nil, "Invalid", "Saved coordinates are unreadable."
        end
        local hint = place and ("Saved at " .. coords(place)) or "No position saved."
        if row[3] == "save" then return true, place and "Replace" or "Save", hint end
        if place then return place, "Go", hint end
        return nil, "Empty", hint
    end
    return nil, "Unavailable", "This game feature could not be loaded."
end

function A.resolve(player, row)
    local id = row[1]
    if retryAt[id] and getTimestampMs() < retryAt[id] then
        return nil, "Unavailable", "Retrying shortly. See console.txt."
    end
    local ok, option, state, hint = pcall(resolve, player, row)
    if not ok then
        A.report(id, option)
        retryAt[id] = getTimestampMs() + 5000
        return nil, "Unavailable", "Retrying shortly. See console.txt."
    end
    retryAt[id] = nil
    if state == "Unavailable" then A.report(id, hint) end
    return option, state, hint
end

-- Recheck permissions and current state at click time, including pinned results.
function A.active(player)
    local rows = {}
    for _, category in ipairs(PZTCatalog) do
        for _, row in ipairs(category.rows) do
            if row.kind == "power" then
                local option, state = A.resolve(player,row)
                if option and state == "ON" then table.insert(rows,row) end
            elseif PZTSurvival.enabled(player,row) or PZTHealth.enabled(player,row) or PZTCharacter.enabled(player,row) then
                table.insert(rows,row)
            end
        end
    end
    return rows
end

local function disable(player,row)
    if row.kind == "character" then return PZTCharacter.stop(player) end
    if row.kind == "health" then return PZTHealth.stop(player) end
    if row.kind ~= "power" then return PZTSurvival.stop(player,row) end
    local option, state = A.resolve(player,row)
    if not option or state ~= "ON" then return false end
    option.setValue({player=player},false)
    return true
end

function A.execute(player, row, confirmed)
    local option, state = A.resolve(player, row)
    if not option then return state end
    if row.kind == "health" then return PZTHealth.apply(player,row,option,confirmed) end
    if row.kind == "character" then return PZTCharacter.apply(player,row,option,state,confirmed) end
    if row.kind == "speed" or row.kind == "lock" or row.kind == "weight" then
        return PZTSurvival.apply(player,row,option)
    end
    if row.kind == "active" then
        local active = A.active(player)
        if #active == 0 then return "No available powers are active." end
        if not confirmed then return "Click again to disable all available active powers.", "confirm" end
        local count = 0
        for _, item in ipairs(active) do
            local ok, changed = pcall(disable,player,item)
            if not ok then A.report("disable/" .. item[1],changed)
            elseif changed then count = count+1 end
        end
        if count > 0 and isClient() then sendPlayerExtraInfo(player) end
        return "Disabled " .. count .. " of " .. #active .. " powers."
    end
    if row.kind == "setting" then return PZTSettings.apply(A.preferences(player),row,confirmed) end
    if row.kind == "power" then
        option.setValue({ player = player }, state ~= "ON")
        if isClient() then sendPlayerExtraInfo(player) end
        return row[2] .. (state == "ON" and " disabled." or " enabled.")
    elseif row.kind == "editor" then
        if row[1] == "Items" then return nil,"items" end
        option(player)
        return nil, "close"
    elseif row.kind == "stat" then
        local stats = player:getStats()
        if row[1] == "RestoreAll" then
            for _, id in ipairs(resetIds) do stats:set(CharacterStat[id], 0) end
            return "All six needs reset."
        end
        stats:set(option, 0)
        return row[2] .. " completed."
    elseif row.kind == "travel" then
        local places = A.preferences(player).places
        local here = position(player)
        if row[3] == "save" then
            if state == "Replace" and not confirmed then
                return "Click again to replace the saved location.", "confirm"
            end
            places[row[4]] = here
            return "Location " .. row[4] .. " saved at " .. coords(here)
        end
        if not confirmed then return "Click again to travel to " .. coords(option), "confirm" end
        player:teleportTo(option.x, option.y, option.z)
        places.back = here
        return "Travel requested to " .. coords(option)
    end
end

require "PZT/Catalog"

PZTActions = {}
local A = PZTActions
local session = { pins = {} }

function A.preferences(player)
    if isMultiplayer() then return session end
    local data = player:getModData()
    if not data.PZT_v1 then data.PZT_v1 = { pins = {}, places = {} } end
    return data.PZT_v1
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
    local windows = { Items = ISItemsListViewer, Character = ISPlayerStatsUI,
        Climate = ClimateControlDebug, Recipes = ISCraftRecipeDbgWindow }
    local window = windows[row[1]]
    if window and window.OnOpenPanel then
        return function() window.OnOpenPanel() end
    end
end

local function power(player, row)
    local list = ISAdminPowerUI and ISAdminPowerUI.OptionById
    local option = list and list[row[1]]
    if not option then return nil, "Unavailable" end
    if isMultiplayer() then
        local role = player:getRole()
        if not isClient() or not role or not option.capability or
                not role:hasCapability(option.capability) then
            return nil, "Locked", "The server must grant this power to your role."
        end
    end
    local ok, value = pcall(option.getValue, { player = player })
    if not ok then return nil, "Unavailable" end
    return option, value and "ON" or "OFF", option.tooltip
end

function A.resolve(player, row)
    if row.kind == "power" then return power(player, row) end
    if isMultiplayer() then return nil, "Solo only", "Available in single-player." end
    if row.kind == "editor" then
        local launch = editor(row)
        if launch then return launch, "Open", row[3] end
    elseif row.kind == "stat" then
        if row[1] == "RestoreAll" then return true, "Apply", "Reset all six listed values to zero." end
        local stat = CharacterStat and CharacterStat[row[1]]
        if stat then return stat, "Apply", "One-time reset. Normal changes resume immediately." end
    elseif row.kind == "travel" then
        if player:getVehicle() then return nil, "On foot", "Exit the vehicle first." end
        local place = A.preferences(player).places[row[4]]
        local hint = place and ("Saved at " .. coords(place)) or "No position saved."
        if row[3] == "save" then return true, place and "Replace" or "Save", hint end
        if place then return place, "Go", hint end
        return nil, "Empty", hint
    end
    return nil, "Unavailable", "This game feature could not be loaded."
end

-- Recheck permissions and current state at click time, including pinned results.
function A.execute(player, row, confirmed)
    local option, state = A.resolve(player, row)
    if not option then return state end
    if row.kind == "power" then
        option.setValue({ player = player }, state ~= "ON")
        if isClient() then sendPlayerExtraInfo(player) end
        return row[2] .. (state == "ON" and " disabled." or " enabled.")
    elseif row.kind == "editor" then
        option(player)
        return nil, "close"
    elseif row.kind == "stat" then
        local stats = player:getStats()
        if row[1] == "RestoreAll" then
            local targets = {}
            for _, category in ipairs(PZTCatalog) do
                if category.kind == "stat" then
                    for _, item in ipairs(category.rows) do
                        if item ~= row then
                            local stat = CharacterStat[item[1]]
                            if not stat then return "Missing stat. No changes made." end
                            table.insert(targets, stat)
                        end
                    end
                end
            end
            for _, stat in ipairs(targets) do stats:set(stat, 0) end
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

require "PZT/Catalog"
require "PZT/Settings"
require "PZT/Survival"
require "PZT/Health"
require "PZT/Protection"
require "PZT/Solo"
require "PZT/Character"
require "PZT/ItemBrowser"
require "PZT/Recipes"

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
        and math.abs(place.x) < 2147483647 and math.abs(place.y) < 2147483647
        and place.z >= -32 and place.z < 32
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
    if row[1] == "Recipes" then return ISCraftRecipeOverviewPanel and PZTRecipes.open end
    local windows = { Character = ISPlayerStatsUI, Climate = ClimateControlDebug }
    local window = windows[row[1]]
    if window and window.OnOpenPanel then
        return function() window.OnOpenPanel() end
    end
end

-- Several vanilla getters read menu flags even when the game refused the change.
local playerFlags = {
    FastMove="isFastMoveCheat", BuildCheat="isBuildCheat", FarmingCheat="isFarmingCheat",
    HealthCheat="isHealthCheat", MechanicsCheat="isMechanicsCheat", MoveableCheat="isMovablesCheat",
    BrushTool="isCanUseBrushTool", LootZed="canUseLootZed", LootLog="canUseLootLog", AnimalCheat="isAnimalCheat",
}

-- Build 42.23 separates the local toggle from the effective player
-- state, which may also include a flag set by the server.
local sharedFlags = {
    GodMod = { "GOD_MODE", "isGodMod" },
    Invisible = { "INVISIBLE", "isInvisible" },
    NoClip = { "NO_CLIP", "isNoClip" },
}

local function localFlag(player, flag)
    local key = flag and CheatType and CheatType[flag[1]]
    if key and player.isCheatSet then return player:isCheatSet(key) == true end
    return nil
end

local function powerState(player,row,option)
    if option.solo then return option.getValue({player=player}) == true end
    local method = playerFlags[row[1]]
    if method and player[method] then return player[method](player) == true end
    return option.getValue({player=player}) == true
end

-- Solo debug bindings. Prefer the game's callbacks for powers with menu flags.
local menuFlags = {
    FastMove="ISFastTeleportMove", BuildCheat="ISBuildMenu", FarmingCheat="ISFarmingMenu",
    HealthCheat="ISHealthPanel", MechanicsCheat="ISVehicleMechanics", MoveableCheat="ISMoveableDefinitions",
    BrushTool="BrushToolManager", LootZed="ISLootZed", LootLog="ISLootLog", AnimalCheat="AnimalContextMenu",
}

local function writePower(player,row,option,requested)
    local context = {player=player}
    local ok,err = pcall(option.setValue,context,requested)
    local actual = powerState(player,row,option)
    if not ok or actual ~= requested then
        if option.solo then A.report(row[1],err or 'Local effect unavailable') return false end
        -- Vanilla callbacks may set the menu flag before calling the player setter.
        local menu = menuFlags[row[1]] and _G[menuFlags[row[1]]]
        if menu then
            menu.cheat = actual
        elseif ok and playerFlags[row[1]] and option.getValue(context) ~= actual then
            option.setValue(context,actual)
        end
        A.report("execute/" .. row[1],ok and "The game rejected the requested state." or err)
        return false
    end
    return true
end

local soloPowers = {}
local function bindPower(id, getter, setter)
    soloPowers[id] = {
        getter = getter, setter = setter,
        getValue = function(ctx)
            local value = localFlag(ctx.player,sharedFlags[id])
            if value ~= nil then return value end
            return ctx.player[getter](ctx.player)
        end,
        setValue = function(ctx,value)
            ctx.player[setter](ctx.player,value)
            local menu = menuFlags[id] and _G[menuFlags[id]]
            if menu then menu.cheat = ctx.player[getter](ctx.player) == true end
        end,
    }
end
for id,getter in pairs(playerFlags) do
    local suffix = getter:sub(1,2) == "is" and getter:sub(3) or ("C" .. getter:sub(2))
    bindPower(id,getter,"set" .. suffix)
end
bindPower("GodMod","isGodMod","setGodMod")
bindPower("ZombiesDontAttack","isZombiesDontAttack","setZombiesDontAttack")
bindPower("Invisible","isInvisible","setInvisible")
bindPower("NoClip","isNoClip","setNoClip")
bindPower("UnlimitedCarry","isUnlimitedCarry","setUnlimitedCarry")
bindPower("UnlimitedEndurance","isUnlimitedEndurance","setUnlimitedEndurance")
bindPower("UnlimitedAmmo","isUnlimitedAmmo","setUnlimitedAmmo")
bindPower("KnowAllRecipes","isKnowAllRecipes","setKnowAllRecipes")
bindPower("TimedActionInstant","isTimedActionInstantCheat","setTimedActionInstantCheat")
bindPower("FishingCheat","isFishingCheat","setFishingCheat")
bindPower("CanSeeAll","canSeeAll","setCanSeeAll")
bindPower("CanHearAll","canHearAll","setCanHearAll")
bindPower("AnimalExtraValues","isAnimalExtraValuesCheat","setAnimalExtraValuesCheat")
bindPower("AlwaysDay","isAlwaysDayCheat","setAlwaysDayCheat")

local function power(player, row)
    local list = ISAdminPowerUI and ISAdminPowerUI.OptionById
    local option = list and list[row[1]]
    if not isMultiplayer() then
        if not getDebug() then
            local solo = PZTProtection.option(player,row[1]) or PZTSolo.option(player,row[1])
            if solo then return solo, powerState(player,row,solo) and "ON" or "OFF", solo.tooltip end
            return nil, "Not supported", "This power is unavailable in normal single-player on this build."
        end
        local direct = soloPowers[row[1]]
        local menu = menuFlags[row[1]]
        local useMenu = menu and _G[menu] and option and type(option.getValue) == "function"
            and type(option.setValue) == "function"
        if direct and not useMenu and player[direct.getter] and player[direct.setter] then
            return direct, powerState(player,row,direct) and "ON" or "OFF", option and option.tooltip
        end
    end
    if not option or type(option.getValue) ~= "function" or type(option.setValue) ~= "function" then
        return nil, "Unavailable", "Missing power definition or callback."
    end
    if isMultiplayer() then
        local role = player:getRole()
        local flag = sharedFlags[row[1]]
        local effective = flag and player[flag[2]]
        if isClient() and role and effective and localFlag(player,flag) == false
                and effective(player) then
            return nil, "ON (locked)", "Active through the server. Your local switch is off."
        end
        if not isClient() or not role or not option.capability or
                not role:hasCapability(option.capability) then
            -- A host may set these flags even when the recipient cannot.
            -- Never expose the setter or include them in Disable Active Powers.
            if isClient() and role and flag
                    and powerState(player,row,option) then
                return nil, "ON (locked)", "Active on your character. Your server role cannot change it."
            end
            return nil, "Locked", "The server must grant this power to your role."
        end
        -- Build 42 checks ManipulateZombie in the menu and a separate
        -- capability in the character setter. Require both at click time.
        if row[1] == "ZombiesDontAttack" then
            local required = Capability and Capability.UseZombieDontAttackCheat
            if not required or not role:hasCapability(required) then
                return nil, "Locked", "Your role also needs UseZombieDontAttackCheat."
            end
        end
    end
    local value = powerState(player,row,option)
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
    return writePower(player,row,option,false)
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
        if count > 0 and isClient() then
            sendPlayerExtraInfo(player)
            return "Sent changes for " .. count .. " of " .. #active .. " powers to the server."
        end
        return "Disabled " .. count .. " of " .. #active .. " powers."
    end
    if row.kind == "setting" then return PZTSettings.apply(A.preferences(player),row,confirmed) end
    if row.kind == "power" then
        local requested = state ~= "ON"
        local label = option.label or row[2]
        if requested and option.label and row[1] == "GodMod" and not confirmed then
            return "Click again to heal all current injuries and enable Hit Guard + Heal.", "confirm"
        end
        if not writePower(player,row,option,requested) then
            return label .. " was not changed by the game."
        end
        if isClient() then
            sendPlayerExtraInfo(player)
            return "Sent " .. label .. " change to the server."
        end
        return label .. (state == "ON" and " disabled." or " enabled.")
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
        if not validPlace(here) then return "Current position is unavailable." end
        if row[3] == "save" then
            if state == "Replace" and not confirmed then
                return "Click again to replace the saved location.", "confirm"
            end
            places[row[4]] = here
            return "Location " .. row[4] .. " saved at " .. coords(here)
        end
        if not confirmed then return "Click again to travel to " .. coords(option), "confirm" end
        if coords(here) == coords(option) then return "Already on the destination tile." end
        -- Both Build 42 overloads target tiles. Floor before crossing the
        -- Lua/Java boundary so fractional basement coordinates stay below zero.
        player:teleportTo(math.floor(option.x),math.floor(option.y),math.floor(option.z))
        if coords(position(player)) ~= coords(option) then
            return "Destination not reached. Return location unchanged."
        end
        places.back = here
        return "Traveled to " .. coords(option)
    end
end

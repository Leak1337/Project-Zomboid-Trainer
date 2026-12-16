-- Transient controls belong to one local character and never enter a save or profile.
PZTSurvival = {}
local S = PZTSurvival
local owner, originalSpeed
local locks = {}
local rates = {1.25, 1.5, 2}
local speed = 0
local nextUpdate = 0

local function restore()
    if owner and originalSpeed then
        local ok, err = pcall(function() owner:setSpeedMod(originalSpeed) end)
        if not ok then
            PZTActions.report("restoreSpeed",err)
            return false
        end
    end
    originalSpeed, speed = nil, 0
    return true
end

local function clear()
    restore()
    owner, originalSpeed, speed, locks, nextUpdate = nil, nil, 0, {}, 0
end

local function forPlayer(player)
    if owner ~= player then
        clear()
        owner = player
    end
end

function S.enabled(player,row)
    if player ~= owner or isMultiplayer() then return false end
    if row.kind == "speed" then return speed > 0 end
    return row.kind == "lock" and locks[row[1]] ~= nil
end

function S.resolve(player,row)
    if isMultiplayer() then return nil,"Solo only" end
    forPlayer(player)
    if row.kind == "lock" then
        local stat = CharacterStat and CharacterStat[row[3]]
        if not stat then return nil,"Unavailable","Missing stat: " .. row[3] end
        return stat, locks[row[1]] and "ON" or "OFF", "Keep this value at the game default until disabled."
    elseif row.kind == "speed" then
        if not player.getSpeedMod or not player.setSpeedMod then
            return nil,"Unavailable","Movement modifier is unavailable."
        end
        return true, speed == 0 and "OFF" or (rates[speed] .. "x"), "Cycle 1.25x, 1.5x, 2x and original movement modifier."
    elseif row.kind == "weight" then
        local nutrition = player:getNutrition()
        if not nutrition then return nil,"Unavailable","Nutrition is unavailable." end
        local weight = nutrition:getWeight()
        if not (weight >= 30 and weight <= 130) then
            return nil,"Limit","Body weight is outside the supported range of 30 to 130 kg."
        end
        local target = math.max(30, math.min(130, weight+row[3]))
        local hint = "Change body weight by one kilogram within 30 to 130 kg."
        if target == weight then return nil,"Limit",hint end
        return target, math.floor(weight*10+0.5)/10 .. " kg", hint
    end
    return nil,"Unavailable","Unknown control."
end

function S.stop(player,row)
    if not S.enabled(player,row) then return false end
    if row.kind == "speed" then return restore() end
    locks[row[1]] = nil
    return true
end

function S.apply(player,row,value)
    if isMultiplayer() or player ~= owner then return "Unavailable" end
    if row.kind == "lock" then
        if S.stop(player,row) then return row[2] .. " disabled." end
        player:getStats():reset(value)
        locks[row[1]] = value
        return row[2] .. " enabled."
    elseif row.kind == "speed" then
        if speed == #rates then
            if restore() then return "Original movement modifier restored." end
            return "Could not restore movement. Check console.txt."
        end
        local base = originalSpeed or player:getSpeedMod()
        if not base or base <= 0 then return "Try again while on foot." end
        player:setSpeedMod(base*rates[speed+1])
        originalSpeed, speed = base, speed+1
        return "Movement modifier: " .. rates[speed] .. "x"
    elseif row.kind == "weight" then
        player:getNutrition():setWeight(value)
        return "Weight set to " .. math.floor(value*10+0.5)/10 .. " kg."
    end
end

local function resetStat(player, stat)
    player:getStats():reset(stat)
end

local function updateSpeed(player)
    local target = originalSpeed*rates[speed]
    if math.abs(player:getSpeedMod()-target) > 0.0001 then player:setSpeedMod(target) end
end

local function update(player)
    if not owner or player ~= owner then return end
    if isMultiplayer() or player ~= getSpecificPlayer(0) or player:isDead() then
        clear()
        return
    end
    if speed > 0 then
        local ok, err = pcall(updateSpeed,player)
        if not ok then
            PZTActions.report("speed",err)
            restore()
        end
    end
    local now = getTimestampMs()
    if now < nextUpdate then return end
    nextUpdate = now + 250
    for id,stat in pairs(locks) do
        local ok, err = pcall(resetStat,player,stat)
        if not ok then
            locks[id] = nil
            PZTActions.report(id,err)
        end
    end
end

Events.OnPlayerUpdate.Add(update)
Events.OnPlayerDeath.Add(function(player) if player == owner then clear() end end)
Events.OnMainMenuEnter.Add(clear)

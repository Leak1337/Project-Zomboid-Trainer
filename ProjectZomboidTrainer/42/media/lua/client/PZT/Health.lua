-- Health operations are local to the first single-player character.
PZTHealth = {}
local H = PZTHealth
local owner
local nextCheck = 0

local function stop()
    owner = nil
    nextCheck = 0
end

function H.enabled(player,row)
    return row[1] == "AutoHeal" and player == owner and not isMultiplayer()
end

function H.stop(player)
    if owner ~= player then return false end
    stop()
    return true
end

local requiredStats = {
    CureVirus = {"ZOMBIE_INFECTION","ZOMBIE_FEVER"},
    EasePain = {"PAIN"},
    CureIllness = {"POISON","FOOD_SICKNESS","SICKNESS"},
}

function H.resolve(player,row)
    if isMultiplayer() then return nil,"Solo only" end
    local body = player:getBodyDamage()
    if not body then return nil,"Unavailable","Missing body data." end
    local id = row[1]
    if id == "AutoHeal" then
        return body, owner == player and "ON" or "OFF", row[3]
    end
    if row.part then
        local partType = BodyPartType and BodyPartType[row.part]
        local part = partType and body:getBodyPart(partType)
        if not part then return nil,"Unavailable","Missing body part." end
        local health = math.floor(part:getHealth())
        local injured = part:HasInjury() or health < 100
        if not injured then return nil,"Healthy","No injury on this body part." end
        return part,"Heal " .. health .. "%","Restore only this body part. The percentage shows current health."
    end
    for _, key in ipairs(requiredStats[id] or {}) do
        if not (CharacterStat and CharacterStat[key]) then
            return nil,"Unavailable","Missing stat: " .. key
        end
    end
    return body,id == "FullHeal" and "Heal" or "Clear",row[3]
end

local function allParts(body,fn)
    local parts = body:getBodyParts()
    for i=0,parts:size()-1 do fn(parts:get(i)) end
end

local function stopBleeding(part)
    part:setBleedingTime(0)
    part:setBleeding(false)
end

local function clearVirus(part)
    part:SetInfected(false)
    part:SetFakeInfected(false)
end

local function clearWound(part)
    part:setWoundInfectionLevel(0)
    part:setInfectedWound(false)
end

function H.apply(player,row,target,confirmed)
    if isMultiplayer() then return "Solo only" end
    local id = row[1]
    if id == "AutoHeal" and H.stop(player) then return "Auto Heal disabled." end
    if not confirmed then return "Click again to confirm: " .. row[2], "confirm" end
    if row.part then
        target:RestoreToFullHealth()
        player:getBodyDamage():calculateOverallHealth()
        return row[2] .. " restored."
    end
    if id == "AutoHeal" then
        owner, nextCheck = player, 0
        return "Auto Heal enabled for this character."
    elseif id == "FullHeal" then
        target:RestoreToFullHealth()
    elseif id == "StopBleeding" then
        allParts(target,stopBleeding)
    elseif id == "EasePain" then
        allParts(target,function(part) part:setAdditionalPain(0) end)
    elseif id == "CureVirus" then
        allParts(target,clearVirus)
        target:setInfected(false)
        target:setIsFakeInfected(false)
        target:setInfectionTime(-1)
        target:setInfectionMortalityDuration(-1)
    elseif id == "CleanWounds" then
        allParts(target,clearWound)
    elseif id == "CureIllness" then
        target:setHasACold(false)
        target:setColdStrength(0)
        target:setCatchACold(0)
    end
    for _, key in ipairs(requiredStats[id] or {}) do player:getStats():reset(CharacterStat[key]) end
    return row[2] .. " completed."
end

local function healIfNeeded(player)
    local body = player:getBodyDamage()
    if body:getHealth() < 100 or body:HasInjury() then body:RestoreToFullHealth() end
end

Events.OnPlayerUpdate.Add(function(player)
    if not owner or player ~= owner then return end
    if isMultiplayer() or player ~= getSpecificPlayer(0) or player:isDead() then return stop() end
    local now = getTimestampMs()
    if now < nextCheck then return end
    nextCheck = now + 1000
    local ok, err = pcall(healIfNeeded,player)
    if not ok then
        stop()
        PZTActions.report("AutoHeal",err)
    end
end)
Events.OnPlayerDeath.Add(function(player) if player == owner then stop() end end)
Events.OnMainMenuEnter.Add(stop)

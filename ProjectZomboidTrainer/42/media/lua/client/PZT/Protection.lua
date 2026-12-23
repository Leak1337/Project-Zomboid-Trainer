-- Normal solo sessions cannot use the game's debug flags. These effects
-- belong to the current character only and never modify saved preferences.
PZTProtection = {}
local P = PZTProtection
local healing, ignored, priorGuard

local function eligible(player)
    return player and not isMultiplayer() and not isClient() and not getDebug()
        and player == getSpecificPlayer(0) and not player:isDead()
end

local function stopHealing()
    if healing and priorGuard ~= nil then
        local ok,err = pcall(function() healing:setAvoidDamage(priorGuard) end)
        if not ok then PZTActions.report("RestoreGuard",err) end
    end
    healing,priorGuard = nil,nil
end

local function heal(player)
    if player.clearFallDamage then player:clearFallDamage() end
    if player.isOnFire and player:isOnFire() and player.StopBurning then player:StopBurning() end
    if player.isDeathDragDown and player:isDeathDragDown() then player:setDeathDragDown(false) end
    if player.avoidDamage and player.setAvoidDamage then
        if priorGuard == nil then priorGuard = player:avoidDamage() end
        player:setAvoidDamage(true)
    end
    local body = player:getBodyDamage()
    if body:getHealth() < 100 or body:HasInjury() then body:RestoreToFullHealth() end
end

-- Weapon damage events can fire several times between player updates.
if Events.OnPlayerGetDamage then
    Events.OnPlayerGetDamage.Add(function(player)
        if healing and player==healing and eligible(player) then
            local ok,err=pcall(heal,player)
            if not ok then stopHealing() PZTActions.report("HitGuard",err) end
        end
    end)
end

local function dropTarget(zombie)
    if zombie:getTarget() == ignored then
        zombie:setTarget(nil)
        if zombie.setTargetSeenTime then zombie:setTargetSeenTime(0) end
    end
end

local function updateZombie(zombie)
    if not ignored or not zombie or isMultiplayer() or isClient() then return end
    local ok,err = pcall(dropTarget,zombie)
    if not ok then
        P.setIgnored(nil)
        PZTActions.report("ClearZombieTargets",err)
    end
end

function P.setIgnored(player)
    if ignored == player then return end
    if ignored then Events.OnZombieUpdate.Remove(updateZombie) end
    if player then Events.OnZombieUpdate.Add(updateZombie) end
    ignored = player
end

local function clear()
    stopHealing()
    P.setIgnored(nil)
end

Events.OnPlayerUpdate.Add(function(player)
    if not healing and not ignored then return end
    if player ~= getSpecificPlayer(0) then return end
    if not eligible(player) then return clear() end
    if ignored and ignored ~= player then P.setIgnored(nil) end
    if healing ~= player then stopHealing() return end
    local ok,err = pcall(heal,player)
    if not ok then
        stopHealing()
        PZTActions.report("RapidHeal",err)
    end
end)
Events.OnMainMenuEnter.Add(clear)
Events.OnPlayerDeath.Add(function(player)
    if healing == player or ignored == player then clear() end
end)

local options = {
    GodMod = {
        label = "Hit Guard + Heal",
        tooltip = "Block supported hits and restore injuries each update. Fatal damage can still kill you.",
        getValue = function(ctx) return healing == ctx.player end,
        setValue = function(ctx,on)
            stopHealing()
            if on and eligible(ctx.player) then
                healing = ctx.player
                local ok,err = pcall(heal,healing)
                if not ok then stopHealing() error(err) end
            end
        end,
    },
    ZombiesDontAttack = {
        label = "Clear Zombie Targets",
        tooltip = "Makes zombies drop your character as their target on update. Attacks in progress may still land.",
        getValue = function(ctx) return ignored == ctx.player end,
        setValue = function(ctx,on) P.setIgnored(on and ctx.player or nil) end,
    },
}

function P.option(player,id)
    if not options[id] or not eligible(player) then return end
    if id == "ZombiesDontAttack" and not Events.OnZombieUpdate then return end
    return options[id]
end

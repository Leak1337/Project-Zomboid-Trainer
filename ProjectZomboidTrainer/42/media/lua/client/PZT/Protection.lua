-- Normal solo sessions cannot use the game's debug flags. These effects
-- belong to the current character only and never modify saved preferences.
PZTProtection = {}
local P = PZTProtection
local healing, ignored

local function eligible(player)
    return player and not isMultiplayer() and not isClient() and not getDebug()
        and player == getSpecificPlayer(0) and not player:isDead()
end

local function heal(player)
    local body = player:getBodyDamage()
    if body:getHealth() < 100 or body:HasInjury() then body:RestoreToFullHealth() end
end

local function dropTarget(zombie)
    if zombie:getTarget() == ignored then zombie:setTarget(nil) end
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
    healing = nil
    P.setIgnored(nil)
end

Events.OnPlayerUpdate.Add(function(player)
    if not healing and not ignored then return end
    if player ~= getSpecificPlayer(0) then return end
    if not eligible(player) then return clear() end
    if ignored and ignored ~= player then P.setIgnored(nil) end
    if healing ~= player then healing = nil return end
    local ok,err = pcall(heal,player)
    if not ok then
        healing = nil
        PZTActions.report("RapidHeal",err)
    end
end)
Events.OnMainMenuEnter.Add(clear)
Events.OnPlayerDeath.Add(function(player)
    if healing == player or ignored == player then clear() end
end)

local options = {
    GodMod = {
        label = "Rapid Heal",
        tooltip = "Restores injuries on player updates. Cannot prevent instant death. Use -debug for God Mode.",
        getValue = function(ctx) return healing == ctx.player end,
        setValue = function(ctx,on)
            if on then heal(ctx.player) end
            healing = on and ctx.player or nil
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

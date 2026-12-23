-- Local single-player effects. No change to Core.debug or server capabilities.
PZTSolo = {}
local S = PZTSolo
local owner
local active = {}
local options = {}

local function eligible(p)
    return p and not isMultiplayer() and not isClient() and not getDebug()
        and p == getSpecificPlayer(0) and not p:isDead()
end

local function stop(id)
    local state = active[id]
    if not state then return end
    if state.restore then state.restore(owner,state) end
    active[id] = nil
    for _ in pairs(active) do return end
    owner = nil
end

local function clear()
    local ids={}
    for id in pairs(active) do table.insert(ids,id) end
    for _,id in ipairs(ids) do
        local ok,err = pcall(stop,id)
        if not ok then PZTActions.report(id,err) end
    end
    active,owner = {},nil
end

local function define(id,label,hint,available,apply,restore,once)
    options[id] = {
        solo = true, label = label, tooltip = hint, available = available,
        getValue = function(ctx) return owner == ctx.player and active[id] ~= nil end,
        setValue = function(ctx,on)
            local p = ctx.player
            if not eligible(p) then return end
            if owner and owner ~= p then clear() end
            if not on then stop(id) return end
            if active[id] or not available(p) then return end
            local state = {restore=restore}
            if not once then state.update = apply end
            owner,active[id] = p,state
            local ok,err = pcall(apply,p,state)
            if not ok then stop(id) error(err) end
        end,
    }
end

function S.option(player,id)
    local o = options[id]
    if o and eligible(player) and ((owner == player and active[id]) or o.available(player)) then
        return o
    end
end

Events.OnPlayerUpdate.Add(function(p)
    if not owner or p ~= getSpecificPlayer(0) then return end
    if owner ~= p or not eligible(p) then clear() return end
    for id,state in pairs(active) do
        if state.update then
            local ok,err = pcall(state.update,p,state)
            if not ok then
                PZTActions.report(id,err)
                stop(id)
            end
        end
    end
end)
Events.OnPlayerDeath.Add(function(p) if p == owner then clear() end end)
Events.OnMainMenuEnter.Add(clear)

define("UnlimitedEndurance","Unlimited Endurance","Keep endurance full while moving or fighting.",
    function(p) return CharacterStat and CharacterStat.ENDURANCE and p:getStats() end,
    function(p) p:getStats():set(CharacterStat.ENDURANCE,1) end)

define("UnlimitedCarry","High Carry Capacity","Raise carry capacity to 1000 while enabled. Container limits still apply.",
    function(p) return p.getMaxWeight and p.setMaxWeight end,
    function(p,s)
        local weight = p:getMaxWeight()
        if weight < 1000 then s.previous = weight p:setMaxWeight(1000) end
    end,
    function(p,s)
        if s.previous and p:getMaxWeight() == 1000 then p:setMaxWeight(s.previous) end
    end)

define("UnlimitedAmmo","Refill Equipped Gun","Refill the held firearm. Insert a magazine and chamber a round normally.",
    function(p) return p.getPrimaryHandItem and instanceof end,
    function(p)
        local gun = p:getPrimaryHandItem()
        if not gun or not instanceof(gun,"HandWeapon") or not gun:isRanged() or not gun:getAmmoType() then return end
        if gun:getMagazineType() and not gun:isContainsClip() then return end
        local max = gun:getMaxAmmo()
        if max > 0 and gun:getCurrentAmmoCount() < max then gun:setCurrentAmmoCount(max) end
    end)

define("TimedActionInstant","Fast Timed Actions","Finish started, finite timed actions. Continuous actions are skipped.",
    function() return ISTimedActionQueue and ISTimedActionQueue.queues end,
    function(p,s)
        local queue = ISTimedActionQueue.queues[p]
        local a = queue and queue.queue and queue.queue[1]
        if a and a ~= s.last and a.character == p and a.action and a.isStarted and a:isStarted()
            and type(a.maxTime) == "number" and a.maxTime > 1 and a.forceComplete then
            s.last = a
            a:forceComplete()
        end
    end)

-- Only switch the Lua menus used by the running build. Restore their prior
-- state on shutdown even if another character is loaded in the same process.
local function menu(id,name,label,help)
    define(id,label,help,
        function() return type(_G[name]) == "table" and _G[name].cheat ~= true end,
        function(p,s)
            s.menu = _G[name]
            s.old = s.menu.cheat
            s.menu.cheat = true
        end,
        function(p,s)
            if s.menu and s.menu.cheat == true then s.menu.cheat = s.old end
        end,true)
end
menu("HealthCheat","ISHealthPanel","Health Tools","Show extra wound details and treatment options in the health panel.")
menu("MechanicsCheat","ISVehicleMechanics","Mechanics Tools","Enable mechanics menu shortcuts. Some tasks still require tools.")
menu("BuildCheat","ISBuildMenu","Building Tools","Enable building menu shortcuts for supported objects.")
menu("MoveableCheat","ISMoveableDefinitions","Furniture Tools","Enable additional furniture and dismantling options.")
menu("FarmingCheat","ISFarmingMenu","Farming Tools","Show extra crop details and farming options.")
menu("AnimalCheat","AnimalContextMenu","Animal Tools","Show extra animal information and context actions.")
menu("LootZed","ISLootZed","Loot Inspector","Enable the local loot inspection menu.")
menu("LootLog","ISLootLog","Loot Log","Enable the local loot log menu.")

-- Move across obstacles horizontally without changing floors.
local function step(key)
    if not owner or not eligible(owner) or owner:getVehicle() then return end
    local x,y = 0,0
    if key == Keyboard.KEY_UP then x,y = -1,-1
    elseif key == Keyboard.KEY_DOWN then x,y = 1,1
    elseif key == Keyboard.KEY_LEFT then x,y = -1,1
    elseif key == Keyboard.KEY_RIGHT then x,y = 1,-1
    else return end
    local p = owner
    local tx,ty,z = p:getX()+x,p:getY()+y,p:getZ()
    local sq = getCell():getGridSquare(math.floor(tx),math.floor(ty),math.floor(z))
    if sq and sq:TreatAsSolidFloor() and sq:isFree(false) then p:teleportTo(tx,ty,z) end
end
define("FastMove","Arrow Step","Hold an arrow key to step across obstacles onto free floor tiles. On foot only.",
    function(p) return Events.OnKeyKeepPressed and Keyboard and p.teleportTo and getCell end,
    function() Events.OnKeyKeepPressed.Add(step) end,
    function() Events.OnKeyKeepPressed.Remove(step) end,true)

define("NoClip","Reduced Collision","Disable character collision checks on foot. Some obstacles may still block movement.",
    function(p) return p.isCollidable and p.setCollidable and not p:getVehicle() end,
    function(p,s)
        if s.old == nil then s.old=p:isCollidable() end
        p:setCollidable(p:getVehicle() ~= nil and s.old or false)
    end,
    function(p,s) if s.old ~= nil then p:setCollidable(s.old) end end)

define("Invisible","Fade Out","Hide your character model and turn off NPC visibility. Use Clear Zombie Targets for pursuit.",
    function(p) return p.getAlpha and p.getTargetAlpha and p.setAlphaAndTarget and p.isVisibleToNPCs and p.setVisibleToNPCs end,
    function(p,s)
        if s.alpha == nil then
            s.alpha,s.target,s.visible=p:getAlpha(0),p:getTargetAlpha(0),p:isVisibleToNPCs()
        end
        p:setAlphaAndTarget(0,0)
        p:setVisibleToNPCs(false)
    end,
    function(p,s)
        if s.alpha ~= nil then
            p:setAlpha(0,s.alpha)
            p:setTargetAlpha(0,s.target)
            p:setVisibleToNPCs(s.visible)
        end
    end)

define("AlwaysDay","Daylight","Brighten the scene without changing the clock.",
    function() return getClimateManager and getClimateManager() and ClimateManager and ClimateManager.FLOAT_NIGHT_STRENGTH end,
    function(p,s)
        s.values={}
        local cm=getClimateManager()
        for _,pair in ipairs({{ClimateManager.FLOAT_NIGHT_STRENGTH,0},{ClimateManager.FLOAT_DAYLIGHT_STRENGTH,1},{ClimateManager.FLOAT_AMBIENT,1}}) do
            local f=cm:getClimateFloat(pair[1])
            table.insert(s.values,{f,f:isEnableAdmin(),f:getAdminValue()})
            f:setAdminValue(pair[2])
            f:setEnableAdmin(true)
        end
    end,
    function(p,s)
        for _,v in ipairs(s.values) do v[1]:setAdminValue(v[3]) v[1]:setEnableAdmin(v[2]) end
    end,true)

define("FishingCheat","Fast Fishing","Shorten the wait for new casts and attract fish in valid water.",
    function() return Fishing and Fishing.Bobber and Fishing.Bobber.getNibbleTime and Fishing.Bobber.attractFish end,
    function(p,s)
        local b=Fishing.Bobber
        s.b,s.wait,s.attract=b,b.getNibbleTime,b.attractFish
        s.fast=function(self,...)
            if self.player==p and eligible(p) then return 75 end
            return s.wait(self,...)
        end
        s.hook=function(self,...)
            if self.player==p and eligible(p) then return true end
            return s.attract(self,...)
        end
        b.getNibbleTime,b.attractFish=s.fast,s.hook
    end,
    function(p,s)
        if s.b.getNibbleTime==s.fast then s.b.getNibbleTime=s.wait end
        if s.b.attractFish==s.hook then s.b.attractFish=s.attract end
    end,true)

define("BrushTool","Brush Tool Menu","Right-click the ground and choose Brush Tool. World edits may be permanent.",
    function() return BrushToolManager and BrushToolManager.openPanel and Events.OnFillWorldObjectContextMenu end,
    function(p,s)
        s.add=function(index,context,objects,test)
            if index==0 and not test and eligible(p) then
                context:addOption("Brush Tool",p,function(who)
                    if eligible(who) then BrushToolManager.openPanel(who) end
                end)
            end
        end
        Events.OnFillWorldObjectContextMenu.Add(s.add)
    end,
    function(p,s) Events.OnFillWorldObjectContextMenu.Remove(s.add) end,true)

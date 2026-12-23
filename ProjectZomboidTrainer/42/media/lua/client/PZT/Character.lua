require "PZT/Sort"
require "PZT/Catalog"

PZTCharacter = {}
local C = PZTCharacter
local skills, traits
for _, tab in ipairs(PZTCatalog) do
    if tab.kind == "skills" then skills = tab end
    if tab.kind == "traits" then traits = tab end
end
local rates = {1,2,3,5,10}
local steps = {10,50,100,500,1000}
local rate, step, owner, editing = 1, 3, nil, false
local registry = {}

local function reset()
    rate, step, owner = 1, 3, nil
end

function C.enabled(player,row)
    return row[1] == "XPBoost" and owner == player and rate > 1 and not isMultiplayer()
end

function C.stop(player)
    if player ~= owner then return false end
    reset()
    return true
end

local function setXP(player,perk,target)
    local xp = player:getXp()
    local total = math.max(0, math.min(perk:getTotalXpForLevel(10),target))
    local delta = total - xp:getXP(perk)
    if math.abs(delta) < 0.0001 then return false end
    editing = true
    local ok, err = pcall(function() xp:AddXP(perk,delta,false,false,false,false) end)
    editing = false
    if not ok then error(tostring(err)) end
    return math.abs(xp:getXP(perk)-total) < 0.001
end

local function bonus(player,perk,amount)
    if editing or rate == 1 or player ~= owner or not amount or amount <= 0 then return end
    if isMultiplayer() or player ~= getSpecificPlayer(0) or player:isDead() then return reset() end
    local ok, err = pcall(function()
        setXP(player,perk,player:getXp():getXP(perk) + amount*(rates[rate]-1))
    end)
    if not ok then reset() PZTActions.report("XPBoost",err) end
end

if Events.AddXP then Events.AddXP.Add(bonus) end
Events.OnPlayerDeath.Add(function(player) if player == owner then reset() end end)
Events.OnMainMenuEnter.Add(function()
    reset()
    skills.rows, traits.rows, registry = {}, {}, {}
end)

local function add(tab,row)
    row.kind = "character"
    row.search = string.lower(tab.name .. " " .. row[2] .. " " .. row[1])
    table.insert(tab.rows,row)
end

local function byLabel(a,b) return a[2] < b[2] end
local function collectSkills()
    local list = PerkFactory.PerkList
    local entries = {}
    for i=0,list:size()-1 do
        local perk = list:get(i)
        if perk:getParent() ~= Perks.None and perk:getTotalXpForLevel(10) > 0 then
            table.insert(entries,{"Skill_" .. perk:getId(),perk:getName(),skill=perk})
        end
    end
    PZTSort(entries,byLabel)
    for _, row in ipairs(entries) do
        registry[row.skill:getId()] = row.skill
        add(skills,row)
    end
end

local function collectTraits()
    local list = CharacterTraitDefinition.getTraits()
    local entries = {}
    for i=0,list:size()-1 do
        local def = list:get(i)
        table.insert(entries,{"Trait_" .. tostring(def:getType()),def:getLabel(),trait=def})
    end
    PZTSort(entries,byLabel)
    for _,row in ipairs(entries) do add(traits,row) end
end

function C.load()
    if #skills.rows > 0 and #traits.rows > 0 then return end
    skills.rows, traits.rows, registry = {}, {}, {}
    add(skills,{"XPBoost","XP Multiplier"})
    add(skills,{"MaxSkills","Max All Skills",level=10})
    add(skills,{"Technician","Technician Preset",level=5,ids={"Mechanics","Electricity"}})
    add(skills,{"Homestead","Homesteader Preset",level=5,ids={"Farming","Cooking"}})
    add(skills,{"Outdoors","Outdoors Preset",level=5,ids={"Fishing","Trapping"}})
    local ok,err = pcall(collectSkills)
    if not ok then PZTActions.report("Skills",err) end
    ok,err = pcall(collectTraits)
    if not ok then PZTActions.report("Traits",err) end
    if #traits.rows == 0 then add(traits,{"NoTraits","Trait Registry"}) end
end

function C.details(row)
    local rows = {}
    for _, pair in ipairs({{"Back","Back to Results"},{"Up","Raise Level"},{"Down","Lower Level"},
        {"Step","XP Step"},{"Gain","Add XP"},{"Lose","Remove XP"},{"Max","Max This Skill"}}) do
        table.insert(rows,{pair[1],pair[2],kind="character",detail=row.skill})
    end
    return rows
end

function C.resolve(player,row)
    if isMultiplayer() then return nil,"Solo only" end
    local id = row[1]
    if id == "XPBoost" then
        if not Events.AddXP then return nil,"Unavailable","XP events not found." end
        return true,C.enabled(player,row) and rates[rate] .. "x" or "OFF","Cycle XP rewards: 2x, 3x, 5x, 10x, off."
    elseif row.level then
        if #skills.rows <= 5 then return nil,"Unavailable","Skill registry unavailable." end
        if row.ids then
            local names = {}
            for _,key in ipairs(row.ids) do
                if not registry[key] then return nil,"Unavailable","Missing skill: " .. key end
                table.insert(names,registry[key]:getName())
            end
            return true,"Apply","Raise " .. table.concat(names," and ") .. " to at least level 5."
        end
        return true,"Max All","Raise every listed skill to level 10."
    elseif row.trait then
        local def = row.trait
        if player:hasTrait(def:getType()) then return def,"Remove",def:getDescription() end
        local conflicts = def:getMutuallyExclusiveTraits()
        for i=0,conflicts:size()-1 do
            if player:hasTrait(conflicts:get(i)) then return nil,"Conflict","Remove the conflicting trait first." end
        end
        return def,"Add",def:getDescription()
    elseif row.skill then
        return row.skill,"Lv " .. player:getPerkLevel(row.skill),"Edit level and XP for " .. row[2]
    elseif row.detail then
        local perk = row.detail
        local level = player:getPerkLevel(perk)
        local labels = {Back="Back",Up="+1",Down="-1",Step=steps[step] .. " XP",
            Gain="+" .. steps[step],Lose="-" .. steps[step],Max="Level 10"}
        if (level >= 10 and (id == "Max" or id == "Up" or id == "Gain")) or
            (id == "Down" and level == 0) or (id == "Lose" and player:getXp():getXP(perk) <= 0) then
            return nil,"Limit","Skill limit reached."
        end
        return perk,labels[id],perk:getName() .. " / " .. row[2]
    end
    return nil,"Unavailable","Missing game registry."
end

function C.apply(player,row,value,state,confirmed)
    if isMultiplayer() then return "Solo only" end
    local id = row[1]
    if id == "XPBoost" then
        if player ~= owner then reset() owner = player end
        rate = rate % #rates + 1
        return "XP rewards: " .. rates[rate] .. "x"
    elseif row.skill then return nil,"details"
    elseif id == "Back" then return nil,"back"
    elseif id == "Step" then step = step % #steps + 1 return "XP step: " .. steps[step] end
    if not confirmed then
        local action = row.trait and state .. " " .. row[2] or row[2]
        return "Click again to confirm: " .. action,"confirm"
    end
    if row.trait then
        local key = value:getType()
        local remove = state == "Remove"
        local current = player:getCharacterTraits()
        if remove then current:remove(key) else current:add(key) end
        if player:hasTrait(key) == remove then return "The game rejected this trait change." end
        player:modifyTraitXPBoost(key,remove)
        return row[2] .. (remove and " removed." or " added.")
    elseif row.level then
        local changed = 0
        for key,perk in pairs(registry) do
            if not row.ids or key == row.ids[1] or key == row.ids[2] then
                if player:getPerkLevel(perk) < row.level and setXP(player,perk,perk:getTotalXpForLevel(row.level))
                        and player:getPerkLevel(perk) >= row.level then
                    changed = changed+1
                end
            end
        end
        return changed .. " skills raised."
    elseif row.detail then
        local level = player:getPerkLevel(value)
        local target
        if id == "Gain" or id == "Lose" then
            target = player:getXp():getXP(value) + (id == "Gain" and steps[step] or -steps[step])
        else
            target = value:getTotalXpForLevel(id == "Max" and 10 or level + (id == "Up" and 1 or -1))
        end
        if not setXP(player,value,target) then return "The game did not apply the requested XP." end
        return value:getName() .. " / Level " .. player:getPerkLevel(value) .. " / " .. math.floor(player:getXp():getXP(value)) .. " XP"
    end
end

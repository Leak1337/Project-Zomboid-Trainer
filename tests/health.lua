return function(player)
    local body = { parts = {}, heals = 0, infected = true, cold = true }
    local list = {}
    function list:size() return #self end
    function list:get(i) return self[i+1] end
    function body:getBodyParts() return list end
    function body:getBodyPart(id) return self.parts[id] end
    function body:calculateOverallHealth() self.updated = true end
    function body:getHealth() return self.parts.Head.health end
    function body:HasInjury() return self:getHealth() < 100 end
    function body:RestoreToFullHealth()
        self.heals = self.heals+1
        for _, part in ipairs(list) do part:RestoreToFullHealth() end
    end
    function player:getBodyDamage() return body end
    local part = {}
    function part:HasInjury() return self.health < 100 end
    function part:getHealth() return self.health end
    function part:RestoreToFullHealth() self.health = 100 end
    local function setter(key) return function(self,value) self[key] = value end end
    for method,key in pairs({setInfected="infected",setIsFakeInfected="fake",setInfectionTime="time",
        setInfectionMortalityDuration="duration",setHasACold="cold",setCatchACold="catch",setColdStrength="strength"}) do
        body[method] = setter(key)
    end
    for method,key in pairs({setBleedingTime="time",setBleeding="bleeding",setAdditionalPain="pain",
        SetInfected="virus",SetFakeInfected="fake",setInfectedWound="wound",setWoundInfectionLevel="level"}) do
        part[method] = setter(key)
    end
    for _,id in ipairs({"PAIN","ZOMBIE_INFECTION","ZOMBIE_FEVER","POISON","SICKNESS","FOOD_SICKNESS"}) do
        CharacterStat[id] = id
        player.stats[id] = 15
    end
    BodyPartType = {}
    local rows = PZTCatalog[11].rows
    for _,row in ipairs(rows) do
        if row.part then
            BodyPartType[row.part] = row.part
            local p = setmetatable({health=50,bleeding=true,virus=true,wound=true}, {__index=part})
            body.parts[row.part] = p
            table.insert(list,p)
        end
    end
    assert(#list == 17)
    local function run(i)
        local _, result = PZTActions.execute(player,rows[i],false)
        assert(result == "confirm")
        PZTActions.execute(player,rows[i],true)
    end
    run(3)
    for _, p in ipairs(list) do assert(not p.bleeding and p.time == 0 and p.health == 50) end
    run(4)
    assert(player.stats.PAIN == 0 and list[17].pain == 0)
    CharacterStat.ZOMBIE_FEVER = nil
    assert(PZTActions.execute(player,rows[5],true) == "Unavailable" and body.infected)
    CharacterStat.ZOMBIE_FEVER = "ZOMBIE_FEVER"
    run(5)
    assert(not body.infected and body.time == -1 and body.duration == -1 and player.stats.ZOMBIE_FEVER == 0)
    for _, p in ipairs(list) do assert(not p.virus and p.wound and p.health == 50) end
    run(6)
    for _, p in ipairs(list) do assert(not p.wound and p.level == 0) end
    run(7)
    assert(not body.cold and body.strength == 0 and player.stats.POISON == 0 and player.stats.SICKNESS == 0)
    for i=8,#rows do
        run(i)
        assert(body.parts[rows[i].part].health == 100)
        if rows[i+1] then assert(body.parts[rows[i+1].part].health == 50) end
    end
    assert(body.updated and not PZTActions.resolve(player,rows[8]))
    print("Health checks passed for all 17 body parts")
    return body
end

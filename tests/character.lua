return function(player)
    local function list(items)
        function items:get(i) return self[i+1] end
        function items:size() return #self end
        return items
    end
    local skills, known, perks = list({}), {}, {}
    Perks = {None="None"}
    PerkFactory = {PerkList=skills}
    for _,id in ipairs({"Cooking","Fishing","Electricity","Farming","Trapping","Mechanics","Parent"}) do
        local p = {id=id,xp=0}
        function p:getId() return self.id end
        function p:getName() return self.id end
        function p:getParent() return self.id == "Parent" and "None" or "Group" end
        function p:getTotalXpForLevel(level) return level*100 end
        table.insert(skills,p)
        perks[id] = p
    end
    function player:getXp() return self end
    function player:getXP(perk) return perk.xp end
    function player:getPerkLevel(perk) return math.floor(perk.xp/100) end
    function player:AddXP(perk,delta)
        perk.xp = perk.xp+delta
        self.onXP(self,perk,delta)
    end
    local traits = list({})
    for _,id in ipairs({"Brave","Cowardly"}) do
        local t = {id=id}
        function t:getType() return self.id end
        function t:getLabel() return self.id end
        function t:getDescription() return self.id end
        function t:getMutuallyExclusiveTraits() return list({self.id=="Brave" and "Cowardly" or "Brave"}) end
        table.insert(traits,t)
    end
    CharacterTraitDefinition = {getTraits=function() return traits end}
    function player:hasTrait(id) return known[id] end
    function player:getCharacterTraits() return self end
    function player:add(id) known[id] = true end
    function player:remove(id) known[id] = false end
    function player:modifyTraitXPBoost(id,remove) self.boostRemoved = remove end
    return function(tab,click,search,draw,current,menu)
        local function twice(i) click(i) click(i) end
        tab(12)
        assert(#current().results == 11)
        click(1)
        player:AddXP(perks.Cooking,20)
        assert(perks.Cooking.xp == 40)
        player:AddXP(perks.Cooking,-5)
        assert(perks.Cooking.xp == 35)
        search("Cooking")
        click(1)
        assert(current().detail == perks.Cooking and not current().rows[1].pin.visible)
        local add = player.AddXP
        player.AddXP = function() end
        twice(2)
        assert(current().message:find("did not apply",1,true))
        assert(PZTActions.execute(player,PZTCatalog[12].rows[3],true) == "0 skills raised.")
        player.AddXP = add
        twice(2)
        assert(perks.Cooking.xp == 100)
        twice(5)
        assert(perks.Cooking.xp == 200)
        twice(6)
        twice(3)
        assert(perks.Cooking.xp == 0)
        click(4)
        twice(5)
        assert(perks.Cooking.xp == 500)
        twice(7)
        assert(perks.Cooking.xp == 1000)
        click(1)
        assert(not current().detail and #current().results == 1)
        tab(12)
        twice(4)
        assert(perks.Farming.xp == 500 and perks.Cooking.xp == 1000)
        twice(3)
        twice(5)
        assert(perks.Mechanics.xp == 500 and perks.Trapping.xp == 500)
        twice(2)
        assert(perks.Parent.xp == 0 and perks.Trapping.xp == 1000)
        tab(9)
        click(2)
        assert(#PZTActions.active(player)==0)
        tab(13)
        click(1)
        assert(not known.Brave)
        click(1)
        assert(known.Brave and not player.boostRemoved and not current().rows[2].action.enable)
        twice(1)
        assert(not known.Brave and player.boostRemoved)
        tab(12)
        click(1)
        menu()
        assert(#PZTActions.active(player)==0)
        assert(#PZTCatalog[12].rows == 0 and #PZTCatalog[13].rows == 0)
        PZTCharacter.load()
        assert(#PZTCatalog[12].rows == 11 and #PZTCatalog[13].rows == 2)
        print("Skill editor, trait exclusions, presets and XP event checks passed")
    end
end

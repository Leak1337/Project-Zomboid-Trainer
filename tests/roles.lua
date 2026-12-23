-- Run after loading the installed game's admin menu definitions in panel.lua.
-- The fixture contains one role and its space-separated capabilities per line.
return function(path,player,sends,setSoloDebug)
    local roles = {}
    for line in io.lines(path) do
        local name,rest = line:match("^(%S+)%s*(.*)$")
        if name then
            roles[name] = roles[name] or {}
            for cap in rest:gmatch("%S+") do roles[name][cap] = true end
        end
    end
    assert(roles.user and roles.admin, "Expected user and admin role data")
    local grants,flags,host = {},{},{}
    CheatType = {GOD_MODE="GodMod", INVISIBLE="Invisible", NO_CLIP="NoClip"}
    function player:isCheatSet(key)
        assert(key)
        return flags[key] == true
    end
    function player:hasCapability(id) return grants[id] == true end
    for _,menu in ipairs({"ISFastTeleportMove","ISBuildMenu","ISFarmingMenu","ISHealthPanel",
        "ISVehicleMechanics","ISMoveableDefinitions","BrushToolManager","ISLootZed","ISLootLog","AnimalContextMenu"}) do
        _G[menu] = {cheat=false}
    end
    -- Simulate only the Java boundary. Use the actual game's Lua callbacks.
    for _,suffix in ipairs({"GodMod","Invisible","ZombiesDontAttack","UnlimitedEndurance","UnlimitedCarry",
        "HealthCheat","NoClip","FastMoveCheat","TimedActionInstantCheat","KnowAllRecipes","MechanicsCheat",
        "UnlimitedAmmo","BuildCheat","MovablesCheat","FarmingCheat","FishingCheat","AnimalCheat",
        "AnimalExtraValuesCheat","AlwaysDayCheat","CanSeeAll","CanHearAll","CanUseBrushTool","CanUseLootZed","CanUseLootLog"}) do
        local key = suffix
        player["set"..key] = function(_,v) flags[key] = v end
        local getter = key:sub(1,3)=="Can" and key~="CanUseBrushTool" and "c"..key:sub(2) or "is"..key
        player[getter] = function() return flags[key] == true or host[key] == true end
    end
    local adminPanel,before = ISAdminPowerUI,sends()
    ISAdminPowerUI = nil
    setSoloDebug(true)
    for i=1,4 do
        for _,row in ipairs(PZTCatalog[i].rows) do
            local id = row[1]
            assert(select(2,PZTActions.resolve(player,row))=="OFF",id)
            PZTActions.execute(player,row)
            assert(select(2,PZTActions.resolve(player,row))=="ON",id)
        end
    end
    assert(#PZTActions.active(player)==24 and ISBuildMenu.cheat and ISLootLog.cheat)
    PZTActions.execute(player,PZTCatalog[9].rows[1],true)
    assert(#PZTActions.active(player)==0 and not ISBuildMenu.cheat and not ISLootLog.cheat)
    setSoloDebug(false)
    grants = roles.admin
    assert(not PZTActions.resolve(player,PZTCatalog[3].rows[1]) and sends()==before)
    ISAdminPowerUI = adminPanel
    print("Solo debug bindings passed for all 24 powers without the admin panel")
    local setter = player.setBuildCheat
    local build = PZTCatalog[3].rows[1]
    for _,reject in ipairs({function() end,function() error("Rejected build change") end}) do
        player.setBuildCheat = reject
        local message = PZTActions.execute(player,build)
        assert(message:find("not changed",1,true))
        assert(not ISBuildMenu.cheat and not player:isBuildCheat() and sends()==before)
    end
    player.setBuildCheat = setter
    -- A host-only flag must not be copied into the local cheat set.
    for _,caps in ipairs({roles.user,roles.admin}) do
        grants = caps
        for _,row in ipairs({PZTCatalog[1].rows[1],PZTCatalog[1].rows[2],PZTCatalog[2].rows[1]}) do
            local id,before = row[1],sends()
            host[id] = true
            assert(PZTActions.execute(player,row) == "ON (locked)",id)
            assert(#PZTActions.active(player)==0 and not flags[id] and sends()==before)
            host[id] = nil
        end
    end
    for name,caps in pairs(roles) do
        grants = caps
        local allowed,locked = 0,0
        for _,group in ipairs(PZTCatalog) do
            for _,row in ipairs(group.rows) do
                if row.kind=="power" then
                    local id = row[1]
                    local expected = caps[ISAdminPowerUI.OptionById[id].capability]
                    if id=="ZombiesDontAttack" then expected = expected and caps.UseZombieDontAttackCheat end
                    local before = sends()
                    local option,state = PZTActions.resolve(player,row)
                    if expected then
                        assert(option and state=="OFF",name.." "..id)
                        PZTActions.execute(player,row)
                        assert(select(2,PZTActions.resolve(player,row))=="ON",id)
                        PZTActions.execute(player,row)
                        assert(select(2,PZTActions.resolve(player,row))=="OFF" and sends()==before+2,id)
                        allowed = allowed+1
                    else
                        assert(not option and state=="Locked",name.." "..id)
                        assert(PZTActions.execute(player,row)=="Locked" and sends()==before,id)
                        locked = locked+1
                    end
                elseif row.kind~="setting" and row.kind~="active" then
                    assert(not PZTActions.resolve(player,row),row[1])
                end
            end
        end
        assert(allowed+locked==24)
        if name=="user" then assert(allowed==0) end
        if name=="admin" then assert(allowed==24) end
        print(name.." simulated permissions, allowed "..allowed..", locked "..locked)
    end
end

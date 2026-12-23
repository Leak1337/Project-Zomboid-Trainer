-- Run from the repository root. Optionally supply the game directory as arg[1].
local visible, press, die, allowed, opened, update, menu
local deaths = {}
local multiplayer, updates, now = false, 0, 1000
local debugMode = true
function getDebug() return debugMode end
local player = { stats = {}, values = {}, data = {}, x = 10.5, y = 52.3, z = 1 }
local function noop() end
function player:isDead() return self.dead end
function player:getRole() return self end
function player:hasCapability(cap) return cap == allowed end
function player:getStats() return self end
function player:reset(id) self.stats[id] = id == "TEMPERATURE" and 37 or 0 end
function player:getNutrition() return self end
function player:getWeight() return self.weight end
function player:setWeight(value) self.weight = value end
function player:getSpeedMod() return self.speed end
function player:setSpeedMod(value) self.speed = value end
function player:set(stat, value) self.stats[stat] = value end
function player:getModData() return self.data end
function player:getX() return self.x end
function player:getY() return self.y end
function player:getZ() return self.z end
function player:getVehicle() return self.vehicle end
function player:getCurrentSquare() return self end
function player:teleportTo(x,y,z)
    assert(x == math.floor(x) and y == math.floor(y) and z == math.floor(z))
    self.x,self.y,self.z = x,y,z
end
function getSpecificPlayer(index) assert(index == 0) return player end
function isMultiplayer() return multiplayer end
function isClient() return multiplayer end
function getTimestampMs() return now end
function sendPlayerExtraInfo(target)
    assert(multiplayer and target == player)
    updates = updates + 1
end
Keyboard = { KEY_F6 = 64, KEY_F7 = 65, KEY_F8 = 66, KEY_F9 = 67, KEY_LCONTROL = 29 }
local ctrl = false
function isKeyDown(key) return ctrl and key == 29 end
UIFont = {}
function getTextManager()
    return { getFontHeight = function() return 16 end,
        MeasureStringX = function(_,_,s) return #s * 8 end }
end
local screenW, screenH = 1280,720
function getCore()
    return { getScreenWidth = function() return screenW end, getScreenHeight = function() return screenH end }
end
Events = {
    OnZombieUpdate = {
        Add = function(fn) assert(not player.zombieUpdate) player.zombieUpdate = fn end,
        Remove = function(fn) assert(player.zombieUpdate == fn) player.zombieUpdate = nil end,
    },
    AddXP = { Add = function(fn) player.onXP = fn end },
    OnKeyPressed = { Add = function(fn) press = fn end },
    OnPlayerDeath = { Add = function(fn) table.insert(deaths,fn) end },
    OnPlayerUpdate = { Add = function(fn)
        local previous = update
        update = function(p) if previous then previous(p) end fn(p) end
    end },
    OnMainMenuEnter = { Add = function(fn)
        local previous = menu
        menu = function() if previous then previous() end fn() end
    end }
}
die = function() for _,fn in ipairs(deaths) do fn(player) end end
ISPanel = { initialise = noop, createChildren = noop, prerender = noop, drawText = noop,
    drawRect = noop, drawTextCentre = noop, drawTextureScaledAspect2 = noop,
    addChild = noop, getX = player.getX, getY = player.getY }
function ISPanel:derive() return setmetatable({}, { __index = self }) end
function ISPanel:new(x, y, width, height)
    return setmetatable({ x=x, y=y, width=width, height=height }, { __index = self })
end
function ISPanel:addToUIManager() self:createChildren() visible = self end
function ISPanel:removeFromUIManager() visible = nil end
ISTextEntryBox = {}
function ISTextEntryBox:new()
    return { text = "", initialise = noop, unfocus = noop, focus = noop, setOnlyNumbers = noop, setClearButton = noop,
        setMaxTextLength = noop, setPlaceholderText = noop,
        setText = function(self,s) self.text = s end, getText = function(self) return self.text end }
end
ISButton = {}
function ISButton:new(x,y,width,height,title,target,callback)
    assert(y+height <= target.height and x+width <= target.width)
    return {
        title=title, enable=true, initialise=noop, visible=true,
        setVisible = function(self, value) self.visible = value end,
        setEnable = function(self, value) self.enable = value end,
        setTitle = function(self, value) self.title = value end,
        click = function(self) assert(self.visible) callback(target,self) end
    }
end
for _, name in ipairs({"ISPanel","ISButton","ISTextEntryBox","ISCollapsableWindow"}) do package.loaded["ISUI/"..name] = true end
package.path = "ProjectZomboidTrainer/42/media/lua/client/?.lua;" .. package.path
local testItems = dofile("tests/items.lua")(player)
require "PZTPanel"
local character = dofile("tests/character.lua")(player)
CharacterStat = { PANIC = "PANIC", TEMPERATURE = "TEMPERATURE" }
ISAdminPowerUI = { OptionById = {} }
local function register(id)
    assert(not ISAdminPowerUI.OptionById[id])
    ISAdminPowerUI.OptionById[id] = {
        capability = id,
        getValue = function(ctx) return ctx.player.values[id] end,
        setValue = function(ctx, value) ctx.player.values[id] = value end
    }
end
for _, category in ipairs(PZTCatalog) do
    for _, row in ipairs(category.rows) do
        if row.kind == "stat" and row[1] ~= "RestoreAll" then CharacterStat[row[1]] = row[1] end
        if row.kind == "power" then register(row[1]) end
    end
end

local function window(name)
    local function open() opened = name end
    return { OnOpenPanel = open, new = function() return {initialise=noop, addToUIManager=open} end }
end
ISSpawnVehicleUI = window("Vehicles")
ISPlayerStatsUI = window("Character")
ClimateControlDebug = window("Climate")
ISSpawnHordeUI = window("Horde")
ISCollapsableWindow = ISPanel:derive()
ISCollapsableWindow.setResizable,ISCollapsableWindow.instantiate = noop,noop
function ISCollapsableWindow:titleBarHeight() return 20 end
function ISCollapsableWindow:addToUIManager() opened = "Recipes" end
ISCollapsableWindow.removeFromUIManager = noop
ISCraftRecipeOverviewPanel = {}
function ISCraftRecipeOverviewPanel:new()
    local panel = {initialise=noop,onResize=noop,entryBox=ISTextEntryBox:new()}
    panel.entryBox.target = panel
    panel.entryBox.getInternalText = panel.entryBox.getText
    panel.list = {items={{item={name="Apple Pie",recipe={getName=function() return "Pie" end},fulltype="Base.Pie"}}},
        setYScroll=noop,clear=function(self) self.items={} end,
        addItem=function(self,name,item) table.insert(self.items,{item=item}) end}
    function panel:onRecipeListSelected(item) self.selected = item end
    return panel
end
local frame = PZTRecipes.open(player)
local removed = false
frame.removeFromUIManager = function() removed = true end
for _,onDeath in ipairs(deaths) do onDeath({}) end
assert(not removed)
local box = frame.overview.entryBox
box:setText("[")
box.onTextChange(box)
assert(not frame.overview.selected)
box:setText("BASE.PIE")
box.onTextChange(box)
assert(frame.overview.selected.name=="Apple Pie")
frame:close()
assert(removed)
opened = nil
local function draw() visible:prerender() end
local function tab(i) visible.tabs[i]:click() draw() end
local function click(i) visible.rows[i].action:click() if visible then draw() end end
local function search(s) visible.search:setText(s) draw() end

press(1)
assert(not visible)
for _, resolution in ipairs({{800,600},{1280,720},{1920,1080}}) do
    screenW, screenH = resolution[1], resolution[2]
    press(64)
    draw()
    assert(visible.x + visible.width <= screenW and visible.y + visible.height <= screenH)
    assert(visible.rows[1].action.tooltip and visible.tabs[0].tooltip)
    press(64)
end
screenW,screenH = 1280,720
player.data.PZT_v1 = { pins = "broken", places = { ["3"] = {x=42,y=5,z=0} } }
press(64)
assert(type(visible.prefs.pins) == "table" and visible.prefs.places["3"].x == 42)
local god = ISAdminPowerUI.OptionById.GodMod
local getter, setter = god.getValue, god.setValue
god.setValue = nil
draw()
assert(not visible.rows[1].action.enable)
god.setValue = setter
local attempts = 0
god.getValue = function() attempts = attempts + 1 error("test failure") end
for i=1,10 do draw() end
assert(attempts == 1 and not visible.rows[1].action.enable)
god.getValue = getter
now = now + 5001
draw()
assert(visible.rows[1].action.enable)
for _,onDeath in ipairs(deaths) do onDeath({}) end
assert(visible and visible.owner == player)
assert(visible.y >= 0 and visible.y+visible.height <= 720)
for i=1,4 do
    tab(i)
    for j,row in ipairs(PZTCatalog[i].rows) do
        click(j)
        assert(player.values[row[1]] and visible.rows[j].action.title == "ON")
        click(j)
        assert(not player.values[row[1]])
    end
end
tab(5)
CharacterStat.THIRST = nil
player.stats.HUNGER = 1
draw()
assert(not visible.rows[7].action.enable)
assert(PZTActions.execute(player,PZTCatalog[5].rows[7]) == "Unavailable")
assert(player.stats.HUNGER == 1)
CharacterStat.THIRST = "THIRST"
draw()
for i=1,6 do
    local id = PZTCatalog[5].rows[i][1]
    click(i)
    assert(player.stats[id] == 0)
    player.stats[id] = 1
end
click(7)
for id in pairs(CharacterStat) do
    if id ~= "PANIC" and id ~= "TEMPERATURE" then assert(player.stats[id] == 0) end
end
for i,row in ipairs(PZTCatalog[6].rows) do
    tab(6)
    click(i)
    if row[1] == "Items" then
        for _,onDeath in ipairs(deaths) do onDeath({}) end
        assert(visible == PZTItemBrowser.current() and visible)
        testItems(visible,draw,function(ms) now=now+ms end)
        visible:back()
        draw()
    else
        assert(not visible and opened == row[1])
        press(64)
    end
end
for _,wh in ipairs({{800,600},{1280,720},{1920,1080}}) do
    screenW,screenH = wh[1],wh[2]
    ctrl = true
    press(67)
    draw()
    assert(visible == PZTItemBrowser.current() and visible.width <= screenW and visible.height <= screenH)
    press(67)
    assert(not visible)
    ctrl = false
    press(64)
end
screenW,screenH = 1280,720
tab(7)
visible.prefs.places["2"] = {x="bad",y=1,z=1}
draw()
assert(visible.rows[4].action.title == "Invalid" and not visible.rows[4].action.enable)
click(3)
assert(visible.rows[3].action.title == "Confirm")
click(3)
assert(visible.rows[4].action.enable)
assert(not visible.rows[2].action.enable)
click(1)
player.x = 25
click(1)
assert(visible.rows[1].action.title == "Confirm")
now = now+5000
draw()
assert(visible.rows[1].action.title == "Replace")
click(2)
assert(player.x == 25)
click(2)
assert(player.x == 10 and player.y == 52)
click(7)
click(7)
assert(player.x == 25)
visible.prefs.places["3"] = {x=40.9,y=50.4,z=-0.25}
assert(PZTActions.execute(player,PZTCatalog[7].rows[6],true):find("Traveled",1,true))
assert(player.x==40 and player.y==50 and player.z==-1)
assert(PZTActions.execute(player,PZTCatalog[7].rows[7],true):find("Traveled",1,true))
assert(player.x==25 and player.z==1)
local back = visible.prefs.places.back
local teleport = player.teleportTo
player.teleportTo = noop
assert(PZTActions.execute(player,PZTCatalog[7].rows[2],true):find("not reached",1,true))
assert(visible.prefs.places.back == back)
player.teleportTo = teleport
visible.prefs.places["3"] = {x=25,y=player.y,z=player.z}
assert(PZTActions.execute(player,PZTCatalog[7].rows[6],true):find("Already",1,true))
assert(visible.prefs.places.back == back)
visible.prefs.places["3"].z = 32
assert(not PZTActions.resolve(player,PZTCatalog[7].rows[6]))
click(2)
assert(visible.pending)
player.vehicle = true
draw()
assert(not visible.rows[1].action.enable and not visible.pending)
player.vehicle = nil
draw()
click(2)
assert(player.x == 25 and visible.pending)
visible.prefs.places["1"].x = 14
click(2)
assert(player.x == 25 and visible.pending)
visible.prefs.places["1"].x = 10.5
search("gOD mode")
assert(#visible.results == 1)
visible.search:setText("Invisible")
local before = player.values.GodMod
visible.rows[1].action:click()
visible.rows[1].pin:click()
assert(player.values.GodMod == before and not visible.prefs.pins.GodMod)
visible.search:setText("gOD mode")
visible.rows[1].pin:click()
press(64)
press(64)
tab(0)
assert(#visible.results == 1 and visible.results[1][1] == "GodMod")
visible.rows[1].pin:click()
draw()
assert(#visible.results == 0 and not visible.rows[1].action.visible)
search("[")
assert(#visible.results == 0)
search("e")
assert(visible.pages > 1)
local previousRow = visible.rows[1].pin.row
local previousPin = visible.prefs.pins[previousRow[1]]
visible.next:click()
visible.rows[1].pin:click()
assert(visible.prefs.pins[previousRow[1]] == previousPin)
draw()
assert(visible.page == 2 and visible.rows[1].action.row == visible.results[8])
visible.prev:click()
assert(visible.page == 1)
tab(8)
local width = visible.width
click(2)
assert(visible.width > width)
click(3)
assert(visible.backgroundColor.a == 0.9)
click(1)
press(64)
assert(visible)
press(65)
assert(not visible)
ctrl = true
press(64)
ctrl = false
assert(visible)
tab(8)
visible.prefs.pins.GodMod = true
click(5)
click(5)
assert(visible.pending)
click(4)
assert(not visible.pending and not visible.rows[6].action.enable)
click(4)
click(4)
local location = visible.prefs.places["1"]
click(7)
click(7)
assert(not visible.prefs.pins.GodMod and visible.backgroundColor.a == 1)
assert(visible.prefs.places["1"] == location)
click(6)
click(6)
assert(visible.prefs.pins.GodMod and visible.backgroundColor.a == 0.9)
visible.prefs.pins.GodMod = nil
assert(visible.prefs.profiles.A.pins.GodMod)
ctrl = true
press(65)
draw()
assert(#visible.results == 0)
player.values.GodMod,player.values.Invisible = true,true
press(66)
ctrl = false
draw()
assert(#visible.results == 3)
player.values.GodMod = false
click(2)
assert(not player.values.GodMod and #visible.results == 2)
click(1)
assert(visible.pending and player.values.Invisible)
player.values.GodMod = true
click(1)
assert(visible.pending and player.values.GodMod and player.values.Invisible)
player.values.GodMod = false
click(1)
assert(visible.pending and player.values.Invisible)
click(1)
assert(not player.values.Invisible and #visible.results == 1)
player.weight,player.speed = 80,0.8
tab(10)
assert(visible.pages == 2)
for i=1,7 do click(i) end
visible.next:click()
draw()
click(1)
assert(player.stats.TEMPERATURE == 37)
click(2)
assert(player.speed == 1)
click(2)
assert(math.abs(player.speed-1.2)<0.001)
click(3)
assert(player.weight == 81)
click(4)
assert(player.weight == 80)
for _,weight in ipairs({145,25}) do
    player.weight = weight
    draw()
    assert(not visible.rows[3].action.enable and not visible.rows[4].action.enable)
end
player.weight = 130
draw()
assert(not visible.rows[3].action.enable)
press(65)
player.stats.HUNGER,player.stats.PANIC,player.speed = 1,70,0.8
now = now+300
update(player)
assert(player.stats.HUNGER == 0 and player.stats.PANIC == 0 and math.abs(player.speed-1.2)<0.001)
press(65)
tab(9)
assert(#visible.results == 10)
click(1)
click(1)
assert(player.speed == 0.8 and #visible.results == 1)
player.stats.HUNGER = 1
now = now+300
update(player)
assert(player.stats.HUNGER == 1)
tab(10)
click(1)
search("Movement Speed")
click(1)
assert(player.speed == 1)
menu()
assert(player.speed == 0.8 and #PZTActions.active(player)==0)
assert(not visible)
press(65)
local body = dofile("tests/health.lua")(player)
character(tab,click,search,draw,function() return visible end,menu)
press(65)
tab(11)
assert(visible.pages == 4)
click(1)
assert(visible.pending and body.heals == 0)
now = now+5000
click(1)
assert(visible.pending and body.heals == 0)
click(1)
assert(body.heals == 1)
click(2)
click(2)
assert(visible.rows[2].action.title == "ON")
update(player)
assert(body.heals == 1)
body.parts.Head.health = 60
now = now+500
update(player)
assert(body.heals == 1)
now = now+500
update(player)
assert(body.heals == 2)
tab(9)
assert(#visible.results == 2)
click(1)
click(1)
assert(#visible.results == 1)
tab(11)
click(2)
click(2)
menu()
assert(#PZTActions.active(player)==0)
press(65)
tab(1)
press(64)
press(65)
multiplayer = true
press(64)
do
    local original = player.hasCapability
    local zombie = PZTCatalog[1].rows[3]
    local originalCaps = Capability
    Capability = {UseZombieDontAttackCheat="ZombieSetter"}
    local grants = {}
    function player:hasCapability(cap) return grants[cap] == true end
    for _,cap in ipairs({"ZombiesDontAttack","ZombieSetter"}) do
        grants[cap] = true
        assert(PZTActions.execute(player,zombie) == "Locked")
        grants[cap] = nil
    end
    grants.ZombiesDontAttack,grants.ZombieSetter = true,true
    assert(PZTActions.resolve(player,zombie))
    grants.ZombieSetter = nil
    assert(PZTActions.execute(player,zombie) == "Locked")
    player.hasCapability,Capability = original,originalCaps
end
ctrl = true
press(67)
ctrl = false
assert(not PZTItemBrowser.current())
assert(PZTItems.spawn(player,PZTItems.index().all[1],1) == 0)
for i=12,13 do
    for _,row in ipairs(PZTCatalog[i].rows) do
        assert(PZTActions.execute(player,row,true) == "Solo only")
    end
end
tab(11)
for _,row in ipairs(PZTCatalog[11].rows) do
    assert(PZTActions.execute(player,row,true) == "Solo only")
end
assert(body.heals == 2)
tab(10)
for _,row in ipairs(PZTCatalog[10].rows) do
    assert(PZTActions.execute(player,row,true) == "Solo only")
end
assert(player.speed == 0.8 and player.weight == 130)
for i=5,7 do
    tab(i)
    for _,row in ipairs(PZTCatalog[i].rows) do
        assert(PZTActions.execute(player,row,true) == "Solo only")
    end
end
tab(1)
allowed = "GodMod"
draw()
assert(visible.rows[1].action.enable and not visible.rows[2].action.enable)
-- The host enabled God Mode after the last draw. A stale OFF click must not undo it.
player.values.GodMod = true
click(1)
assert(player.values.GodMod and updates == 0 and visible.rows[1].action.title == "ON")
allowed = nil
draw()
assert(not visible.rows[1].action.enable and visible.rows[1].action.title == "ON (locked)")
assert(#PZTActions.active(player)==0)
assert(PZTActions.execute(player,PZTCatalog[1].rows[1]) == "ON (locked)" and updates==0)
player.values.GodMod = false
draw()
assert(visible.rows[1].action.title == "Locked")
allowed = "GodMod"
draw()
click(1)
allowed = nil
click(1)
assert(player.values.GodMod and updates == 1)
allowed = "GodMod"
player.values.Invisible = true
tab(9)
assert(#visible.results == 2)
click(1)
click(1)
assert(not player.values.GodMod and player.values.Invisible and updates == 2)
tab(1)
multiplayer, debugMode = false, false
for i=1,4 do
  for _,row in ipairs(PZTCatalog[i].rows) do
    local option, state = PZTActions.resolve(player, row)
    if PZTProtection.option(player,row[1]) or PZTSolo.option(player,row[1]) then
        assert(option and state == "OFF")
    else
        assert(not option and state == "Not supported")
        assert(PZTActions.execute(player, row) == "Not supported")
    end
  end
end
draw()
assert(visible.rows[1].label == "Hit Guard + Heal" and visible.rows[3].label == "Clear Zombie Targets")
-- Check that temporary values are released as a group, including on Kahlua
-- builds where the Lua next() global is unavailable.
do
    local oldNext=next
    local oldMenu=ISBuildMenu
    ISBuildMenu={cheat=false}
    player.weight=17
    function player:getMaxWeight() return self.weight end
    function player:setMaxWeight(value) self.weight=value end
    local carry=PZTCatalog[1].rows[5]
    local build=PZTCatalog[3].rows[1]
    PZTActions.execute(player,carry)
    PZTActions.execute(player,build)
    assert(player.weight==1000 and ISBuildMenu.cheat)
    next=nil
    local message=PZTActions.execute(player,PZTCatalog[9].rows[1],true)
    next=oldNext
    assert(message=="Disabled 2 of 2 powers.",message)
    assert(player.weight==17 and not ISBuildMenu.cheat)
    player.getMaxWeight,player.setMaxWeight=nil,nil
    ISBuildMenu=oldMenu
end
body.parts.Head.health = 75
click(1)
assert(body:getHealth() == 75)
click(1)
assert(body:getHealth() == 100)
body.parts.Head.health = 80
update(player)
assert(body:getHealth() == 100)
click(3)
local zombie = {target=player}
function zombie:getTarget() return self.target end
function zombie:setTarget(p) self.target = p end
player.zombieUpdate(zombie)
assert(not zombie.target)
zombie.target = {}
player.zombieUpdate(zombie)
assert(zombie.target)
-- Two simulated hours at 50 updates per second, with recurring injuries
-- and a second target that the trainer must never change.
do
    local other = {}
    for tick=1,360000 do
        now = now+20
        if tick%300 == 0 then body.parts.Head.health = 60 end
        update(player)
        assert(body:getHealth()==100)
        zombie.target = tick%2==0 and player or other
        player.zombieUpdate(zombie)
        if tick%2==0 then assert(not zombie.target) else assert(zombie.target==other) end
        if tick%3000==0 then
            draw()
            assert(#PZTActions.active(player)==2)
        end
    end
    print("360,000 simulated player and zombie updates passed")
end
tab(9)
assert(#visible.results == 3)
click(1)
click(1)
assert(not player.zombieUpdate and #PZTActions.active(player)==0)
tab(1)
click(3)
multiplayer = true
zombie.target = player
player.zombieUpdate(zombie)
update(player)
assert(zombie.target == player and not player.zombieUpdate)
multiplayer = false
debugMode = true
function player:isBuildCheat() return false end
assert(PZTActions.execute(player,PZTCatalog[3].rows[1]) == "Building was not changed by the game.")
assert(not player.values.BuildCheat)
player.isBuildCheat = nil
local godRow = PZTCatalog[1].rows[1]
local godOption = ISAdminPowerUI.OptionById.GodMod
local setter = godOption.setValue
godOption.setValue = noop
assert(PZTActions.execute(player, godRow) == "God Mode was not changed by the game.")
godOption.setValue = setter
assert(PZTActions.execute(player, godRow) == "God Mode enabled." and player.values.GodMod)
assert(PZTActions.execute(player, godRow) == "God Mode disabled." and not player.values.GodMod)
ISAdminPowerUI = nil
draw()
assert(not visible.rows[1].action.enable)
function player:isGodMod() return self.god end
function player:setGodMod(value) self.god = value end
function player:isZombiesDontAttack() return self.ignored end
function player:setZombiesDontAttack(value) self.ignored = value end
local ignoreRow = PZTCatalog[1].rows[3]
PZTActions.execute(player,godRow)
PZTActions.execute(player,ignoreRow)
assert(player.god and player.ignored)
multiplayer = true
assert(not PZTActions.resolve(player,godRow) and not PZTActions.resolve(player,ignoreRow))
multiplayer = false
PZTActions.execute(player,godRow)
PZTActions.execute(player,ignoreRow)
assert(not player.god and not player.ignored)
-- 42.23 exposes the local switch separately from the effective player state.
CheatType = {GOD_MODE="god"}
function player:isCheatSet(key) return self[key] end
function player:isGodMod() return true end
assert(select(2,PZTActions.resolve(player,godRow))=="OFF")
PZTActions.execute(player,godRow)
assert(player.god)
PZTActions.execute(player,godRow)
assert(not player.god)
debugMode = false
assert(select(2,PZTActions.resolve(player,godRow))=="OFF")
player.isCheatSet,CheatType = nil,nil
function player:isGodMod() return self.god end
for _,reset in ipairs({menu,die}) do
    PZTActions.execute(player,godRow,true)
    PZTActions.execute(player,ignoreRow)
    assert(player.zombieUpdate and #PZTActions.active(player)==2)
    reset()
    assert(not player.zombieUpdate and #PZTActions.active(player)==0)
end
player.dead = true
die()
press(64)
assert(not visible)
print("Panel, permissions, pins, needs, editors, travel, profiles, shortcuts and survival passed")

if arg and arg[1] then
    local f = assert(io.open(arg[1] .. "/media/lua/client/ISUI/AdminPanel/ISAdminPowerUI.lua"))
    local source = f:read("*a")
    f:close()
    multiplayer = false
    Capability = setmetatable({}, {__index=function(_,k) return k end})
    function getText(k) return k end
    local boundary = assert(source:find("function ISAdminPowerUI:initialise",1,true))
    assert(loadstring(source:sub(1,boundary-1)))()
    local count = 0
    for _,category in ipairs(PZTCatalog) do
        for _,row in ipairs(category.rows) do
            if row.kind == "power" then
                local option = assert(ISAdminPowerUI.OptionById[row[1]],row[1])
                assert(option.capability and option.getValue and option.setValue)
                count = count+1
            end
        end
    end
    print(count .. " power definitions verified against game files")
    if arg[2] then
        multiplayer,player.dead = true,false
        dofile("tests/roles.lua")(arg[2],player,function() return updates end,function(solo)
            multiplayer,debugMode = not solo,solo
        end)
    end
end

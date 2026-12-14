-- Each power uses the game's own getter, setter and role capability.
PZTCatalog = {
    { name = "Player", rows = {
        { "GodMod", "God Mode" },
        { "Invisible", "Invisibility" },
        { "ZombiesDontAttack", "Zombies Ignore You" },
        { "UnlimitedEndurance", "Unlimited Endurance" },
        { "UnlimitedCarry", "Unlimited Carry Weight" },
        { "HealthCheat", "Health Tools" },
    } },
    { name = "Actions", rows = {
        { "NoClip", "No Clip" },
        { "FastMove", "Fast Movement" },
        { "TimedActionInstant", "Instant Actions" },
        { "KnowAllRecipes", "All Recipes" },
        { "MechanicsCheat", "Vehicle Mechanics" },
        { "UnlimitedAmmo", "Unlimited Ammo" },
    } },
    { name = "World", rows = {
        { "BuildCheat", "Building" },
        { "MoveableCheat", "Move Furniture" },
        { "FarmingCheat", "Farming" },
        { "FishingCheat", "Fishing" },
        { "AnimalCheat", "Animal Tools" },
        { "AnimalExtraValues", "Animal Details" },
    } },
    { name = "Tools", rows = {
        { "AlwaysDay", "Always Daylight" },
        { "CanSeeAll", "See All" },
        { "CanHearAll", "Hear All" },
        { "BrushTool", "Brush Tool" },
        { "LootZed", "Loot Inspector" },
        { "LootLog", "Loot Log" },
    } },
    { name = "Needs", kind = "stat", rows = {
        { "HUNGER", "Satisfy Hunger" },
        { "THIRST", "Quench Thirst" },
        { "FATIGUE", "Clear Fatigue" },
        { "STRESS", "Relieve Stress" },
        { "BOREDOM", "Clear Boredom" },
        { "UNHAPPINESS", "Clear Unhappiness" },
        { "RestoreAll", "Reset All Six Needs" },
    } },
    { name = "Editors", kind = "editor", rows = {
        { "Items", "Item Spawner", "Search by item name or type and add items to your inventory." },
        { "Vehicles", "Vehicle Spawner", "Choose a vehicle and its options. Stand in an open area." },
        { "Character", "Skills, XP and Traits", "Open the game's player editor. Changes can be permanent." },
        { "Climate", "Weather and Climate", "Inspect and adjust climate settings for this world." },
        { "Horde", "Horde Manager", "Manage zombies near your position. Use a test save." },
        { "Recipes", "Recipe Browser", "Inspect the game's crafting recipes." },
    } },
    { name = "Travel", kind = "travel", rows = {
        { "Save1", "Save Location 1", "save", "1" },
        { "Go1", "Travel to Location 1", "go", "1" },
        { "Save2", "Save Location 2", "save", "2" },
        { "Go2", "Travel to Location 2", "go", "2" },
        { "Save3", "Save Location 3", "save", "3" },
        { "Go3", "Travel to Location 3", "go", "3" },
        { "Return", "Return to Previous Position", "go", "back" },
    } },
    { name = "Settings", kind = "setting", rows = {
        { "Key", "Panel Hotkey" },
        { "Scale", "Panel Size" },
        { "Opacity", "Background Opacity" },
        { "Slot", "Profile Slot" },
        { "Store", "Save Settings and Pins" },
        { "Load", "Load Settings and Pins" },
        { "Reset", "Reset Settings and Pins" },
    } },
    { name = "Active", kind = "active", rows = {
        { "StopAll", "Disable Active Powers" },
    } },
    { name = "Survival", rows = {
        { "KeepFed", "No Hunger", "HUNGER", kind = "lock" },
        { "Hydrate", "No Thirst", "THIRST", kind = "lock" },
        { "StayAwake", "No Fatigue", "FATIGUE", kind = "lock" },
        { "StayCalm", "No Panic", "PANIC", kind = "lock" },
        { "StayHappy", "No Unhappiness", "UNHAPPINESS", kind = "lock" },
        { "StayBusy", "No Boredom", "BOREDOM", kind = "lock" },
        { "Relax", "No Stress", "STRESS", kind = "lock" },
        { "Thermal", "Normal Temperature", "TEMPERATURE", kind = "lock" },
        { "Movement", "Movement Speed", kind = "speed" },
        { "GainWeight", "Weight +1 kg", 1, kind = "weight" },
        { "LoseWeight", "Weight -1 kg", -1, kind = "weight" },
    } },
}

for _, category in ipairs(PZTCatalog) do
    for _, row in ipairs(category.rows) do
        row.kind = row.kind or category.kind or "power"
        row.search = string.lower(category.name .. " " .. row[2] .. " " .. row[1])
    end
end

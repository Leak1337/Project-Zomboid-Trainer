PZTSettings = {}
local S = PZTSettings
local options = {
    Slot = { "A", "B", "C" },
    Key = { "F6", "F7", "F8", "F9" },
    Scale = { 100, 115, 130, 85 },
    Opacity = { 100, 90, 80, 70 },
}

function S.value(prefs, id)
    local values = options[id]
    return values[prefs[id]] or values[1]
end

local function snapshot(source)
    local copy = { pins = {} }
    if type(source.pins) == "table" then
        for id, pinned in pairs(source.pins) do
            if pinned == true then copy.pins[id] = true end
        end
    end
    for id, values in pairs(options) do
        if id ~= "Slot" then copy[id] = values[source[id]] and source[id] or 1 end
    end
    return copy
end

local function saved(prefs)
    if type(prefs.profiles) ~= "table" then prefs.profiles = {} end
    local profile = prefs.profiles[S.value(prefs,"Slot")]
    if type(profile) == "table" then return profile end
end

function S.resolve(prefs, row)
    local id = row[1]
    if id == "Slot" then return true, S.value(prefs,id), "Choose profile A, B or C." end
    if id == "Store" then return true, saved(prefs) and "Replace" or "Save", "Store this layout, hotkey and pins." end
    if id == "Load" then
        local profile = saved(prefs)
        return profile, profile and "Load" or "Empty", "Restore the selected profile."
    end
    if id == "Reset" then return true, "Reset", "Reset the current layout, key and pins. Saved profiles stay intact." end
    local value = S.value(prefs, id)
    local hint = id == "Key" and "Cycle F6 through F9. Left Ctrl + F6 always opens the panel."
        or "Click to cycle presets. Size is limited by the display and font."
    return true, id == "Key" and value or (value .. "%"), hint
end

function S.apply(prefs, row, confirmed)
    local id = row[1]
    if id == "Store" then
        local slot = S.value(prefs,"Slot")
        if saved(prefs) and not confirmed then return "Click again to replace profile " .. slot .. ".", "confirm" end
        prefs.profiles[slot] = snapshot(prefs)
        return "Saved profile " .. slot .. "."
    elseif id == "Load" or id == "Reset" then
        if not confirmed then return "Click again to replace current settings and pins.", "confirm" end
        local source = id == "Load" and saved(prefs) or {}
        for k,v in pairs(snapshot(source)) do prefs[k] = v end
        return nil, "reopen"
    elseif id == "Slot" then
        prefs.Slot = (options.Slot[prefs.Slot] and prefs.Slot or 1) % 3 + 1
        return "Selected profile " .. S.value(prefs,id) .. "."
    end
    local values = options[id]
    local current = values[prefs[id]] and prefs[id] or 1
    prefs[id] = current % #values + 1
    return nil, "reopen"
end

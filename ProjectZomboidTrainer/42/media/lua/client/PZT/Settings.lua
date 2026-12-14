PZTSettings = {}
local S = PZTSettings
local options = {
    Key = { "F6", "F7", "F8", "F9" },
    Scale = { 100, 115, 130, 85 },
    Opacity = { 100, 90, 80, 70 },
}

function S.value(prefs, id)
    local values = options[id]
    return values[prefs[id]] or values[1]
end

function S.resolve(prefs, row)
    local id = row[1]
    local value = S.value(prefs, id)
    local hint = id == "Key" and "Cycle F6 through F9. Left Ctrl + F6 always opens the panel."
        or "Click to cycle presets. Size is limited by the display and font."
    return true, id == "Key" and value or (value .. "%"), hint
end

function S.apply(prefs, row)
    local id = row[1]
    local values = options[id]
    local current = values[prefs[id]] and prefs[id] or 1
    prefs[id] = current % #values + 1
    return nil, "reopen"
end

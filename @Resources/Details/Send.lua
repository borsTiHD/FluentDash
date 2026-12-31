-- Sends values of a dash to its details window, so that they are not collected twice:
--   send, Details = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, config of the window, changed)
--   send(table)     calls Receive(table) in the script of the window, does nothing while the window is not loaded
--   Details(loaded) has to be a global function of the dash, the window calls it when it is loaded (true) and closed (false).
--                   changed() is called afterwards, for a dash that does not send at every update (optional).

local function code(value)
    if type(value) == 'string' then return string.format('%q', value) end
    if type(value) ~= 'table' then return tostring(value) end
    local parts = {}
    for key, v in pairs(value) do parts[#parts + 1] = '[' .. code(key) .. ']=' .. code(v) end
    return '{' .. table.concat(parts, ',') .. '}'
end

return function(SKIN, config, changed)
    local loaded = false
    local function send(values)
        if loaded then SKIN:Bang('!CommandMeasure', 'measureDetails', 'Receive(' .. code(values) .. ')', SKIN:GetVariable('ROOTCONFIG') .. '\\' .. config) end
    end
    return send, function(on)
        loaded = on
        if changed then changed() end
    end
end

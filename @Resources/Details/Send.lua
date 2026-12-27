-- Sends values of a dash to its details window, so that they are not collected twice:
--   send = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, config of the window)
--   send(table)  calls Receive(table) in the script of the window

local function code(value)
    if type(value) == 'string' then return string.format('%q', value) end
    if type(value) ~= 'table' then return tostring(value) end
    local parts = {}
    for key, v in pairs(value) do parts[#parts + 1] = '[' .. code(key) .. ']=' .. code(v) end
    return '{' .. table.concat(parts, ',') .. '}'
end

return function(SKIN, config)
    return function(values)
        SKIN:Bang('!CommandMeasure', 'measureDetails', 'Receive(' .. code(values) .. ')', SKIN:GetVariable('ROOTCONFIG') .. '\\' .. config)
    end
end

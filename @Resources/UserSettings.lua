-- Reads and writes UserSettings.inc: everything the user has set in the settings window or in a skin.
-- Variables.inc includes this file at its end, so its values replace the ones there. It is not part of the repository (.gitignore).
-- Several scripts write it, so save() reads it again first and only changes the given names.
--
-- U = dofile(SKIN:GetVariable('@') .. 'UserSettings.lua')(SKIN)

return function(SKIN)
    local U = {}
    local path = SKIN:GetVariable('ROOTCONFIGPATH') .. 'UserSettings.inc'

    -- Values of an .inc file: name -> text
    function U.readFile(name)
        local values = {}
        local file = io.open(name, 'r')
        if not file then return values end
        for line in file:lines() do
            local key, value = line:match('^([%w%-]+)%s*=%s*(.-)%s*$')
            if key then values[key] = value end
        end
        file:close()
        return values
    end

    function U.read() return U.readFile(path) end

    -- changes: name -> new value, false removes it
    function U.save(changes)
        local values, names = U.read(), {}
        for name, value in pairs(changes) do values[name] = value and tostring(value) or nil end
        for name in pairs(values) do names[#names + 1] = name end
        -- BackgroundStyle has to be above DetailsBackgroundStyle, which can refer to it
        table.sort(names)
        local file, message = io.open(path, 'w')
        if not file then return print('The settings could not be saved: ' .. message) end
        file:write(';Written by the settings window and the skins, these values replace the ones in Variables.inc.\n[Variables]\n')
        for _, name in ipairs(names) do file:write(name, '=', values[name], '\n') end
        file:close()
    end

    return U
end

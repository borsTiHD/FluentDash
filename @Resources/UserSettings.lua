-- Reads and writes UserSettings.inc: everything the user has set in the settings window or in a skin.
-- Variables.inc includes this file at its end, so its values replace the ones there. It is not part of the repository (.gitignore).
-- Several scripts write it, so save() reads it again first and only changes the given names. If the file exists but cannot be read
-- (another program may be using it), nothing is saved, otherwise all other settings would be lost.
--
-- U = dofile(SKIN:GetVariable('@') .. 'UserSettings.lua')(SKIN)

local MISSING = 2              -- error code of io.open() for a file that does not exist

return function(SKIN)
    local U = {}
    local last = {}            -- the values that were read last
    local path = SKIN:GetVariable('ROOTCONFIGPATH') .. 'UserSettings.inc'

    -- Values of an .inc file: name -> text. Empty if there is no such file, nil and a message if it cannot be read.
    function U.readFile(name)
        local values = {}
        local file, message, code = io.open(name, 'r')
        if not file then
            if code == MISSING then return values end
            return nil, message
        end
        for line in file:lines() do
            local key, value = line:match('^([%w%-]+)%s*=%s*(.-)%s*$')
            if key then values[key] = value end
        end
        file:close()
        return values
    end

    -- The last values if the file cannot be read at the moment
    function U.read()
        last = U.readFile(path) or last
        return last
    end

    -- changes: name -> new value, false removes it
    function U.save(changes)
        local values, problem = U.readFile(path)
        if not values then return print('The settings could not be saved: ' .. problem) end
        local names = {}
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

-- Parts of a skin that can be hidden, e.g. CPUShowTop. Everything is visible until it is hidden in the settings window.
-- Saved in Parts.txt in the folder of all skins (CPUShowTop=0), which is not part of the repository (.gitignore).
--
-- P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)

return function(SKIN)
    local P = {}
    local file = SKIN:GetVariable('ROOTCONFIGPATH') .. 'Parts.txt'
    local names, shown = {}, {}    -- names = order in the file, shown = false for a hidden part

    -- All skins use the same file
    function P.read()
        names, shown = {}, {}
        local source = io.open(file, 'r')
        if not source then return end
        for line in source:lines() do
            local name, value = line:match('(%w+)%s*=%s*(%d)')
            if name and shown[name] == nil then
                names[#names + 1] = name
                shown[name] = value ~= '0'
            end
        end
        source:close()
    end

    function P.shown(part) return shown[part] ~= false end

    -- Changes a part and saves it. The skin has to place its meters afterwards.
    function P.toggle(part)
        local visible = not P.shown(part)
        P.read()
        if shown[part] == nil then names[#names + 1] = part end
        shown[part] = visible
        local target, message = io.open(file, 'w')
        if not target then return print('The hidden parts could not be saved: ' .. message) end
        for _, name in ipairs(names) do target:write(name, '=', shown[name] and '1' or '0', '\n') end
        target:close()
        -- The skins below follow as soon as the skin has its new height
        if SKIN:GetMeasure('measureSnap') then SKIN:Bang('[!Delay 100][!CommandMeasure measureSnap "Resized()"]') end
    end

    P.read()
    return P
end

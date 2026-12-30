-- Parts of a skin that can be hidden, e.g. CPUShowTop. Everything is visible until it is hidden in the settings window.
-- A hidden part is saved in UserSettings.inc (CPUShowTop=0), a visible one is not in this file.
--
-- P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)

return function(SKIN)
    local P = {}
    local U = dofile(SKIN:GetVariable('@') .. 'UserSettings.lua')(SKIN)
    local values = {}

    -- All skins use the same file
    function P.read() values = U.read() end

    function P.shown(part) return values[part] ~= '0' end

    -- Changes a part and saves it. The skin has to place its meters afterwards.
    function P.toggle(part)
        U.save({ [part] = P.shown(part) and '0' })
        P.read()
        -- The skins below follow as soon as the skin has its new height
        if SKIN:GetMeasure('measureSnap') then SKIN:Bang('[!Delay 100][!CommandMeasure measureSnap "Resized()"]') end
    end

    P.read()
    return P
end

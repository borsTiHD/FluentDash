-- Parts of a skin that can be hidden, e.g. CPUShowTop. Saved in Variables.inc: 1 = show, 0 = hide.
--
-- P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)

return function(SKIN)
    local P = {}
    local shown = {}

    function P.shown(part)
        if shown[part] == nil then shown[part] = SKIN:GetVariable(part) ~= '0' end
        return shown[part]
    end

    -- Changes a part and saves it. The skin has to place its meters afterwards.
    function P.toggle(part)
        shown[part] = not P.shown(part)
        SKIN:Bang('!WriteKeyValue', 'Variables', part, shown[part] and '1' or '0', SKIN:GetVariable('ROOTCONFIGPATH') .. 'Variables.inc')
    end

    return P
end

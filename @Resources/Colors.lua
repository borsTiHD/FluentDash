-- Colors rings, bars and texts by the value of a measure: normal, yellow or red. Has to come after the measures.
--
-- Colors = <meter> <option> <measure> <yellow> <red> <normal> | ...
--   yellow, red, normal = names of variables (limits and color), e.g.
--   CommitBar BarColor measureCommitPct YellowStarts RedStarts GreenColor

local H
local entries = {}

function Initialize()
    H = dofile(SKIN:GetVariable('@') .. 'Helpers.lua')(SKIN)
    for entry in SELF:GetOption('Colors'):gmatch('[^|]+') do
        local words = {}
        for word in entry:gmatch('%S+') do words[#words + 1] = word end
        entries[#entries + 1] = words
    end
end

function Update()
    for _, e in ipairs(entries) do
        H.set(e[1], e[2], H.level(SKIN:GetMeasure(e[3]):GetValue(), H.var(e[4]), H.var(e[5]), H.var(e[6])))
    end
end

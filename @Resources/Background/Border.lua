-- Line of square corners (Corners\Square.inc). Windows draws it only in its own color, so with BackgroundLineColor the skin draws
-- it on the sides in BackgroundBorder. BackgroundLine=0 hides the line.

function Update()
    local color, hidden = SKIN:GetVariable('BackgroundLineColor', ''), SKIN:GetVariable('BackgroundLine') == '0'
    if color == '' and not hidden then return 0 end

    SKIN:Bang('!SetOption', 'FrostedGlass', 'Border', 'None')
    if not hidden then
        -- Outline is round as long as Windows draws its line
        SKIN:Bang('!SetOption', 'FrostedGlass', 'Corner', 'None')
        local border = SKIN:GetVariable('BackgroundBorder', ''):lower()
        for _, side in ipairs({ 'Left', 'Top', 'Right', 'Bottom' }) do
            if border == 'all' or border:find(side:lower(), 1, true) then
                SKIN:Bang('!SetOption', 'BackgroundLine' .. side, 'SolidColor', color)
            end
        end
    end
    SKIN:Bang('!UpdateMeasure', 'FrostedGlass')
    return 1
end

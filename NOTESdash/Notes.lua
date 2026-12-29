-- Loads and saves one page of the notes. This file has a UTF-8 BOM, so that Rainmeter treats it as Unicode (umlauts, emojis).

local DARK = '20,20,20'        -- text on the bright background of the displayed page

local page                     -- number of the page
local file                     -- in the folder of the skin, not part of the repository (.gitignore)
local saved                    -- content of the file

local function showTab()
    local color = saved == '' and '#textColorDark#' or '#textColor#'
    if SKIN:GetVariable('Page') == page then color = DARK end
    SKIN:Bang('!SetOption', 'Tab' .. page, 'FontColor', color)
    SKIN:Bang('!UpdateMeter', 'Tab' .. page)
end

-- The value of the measure is the initial text of the text field. Setting it with !TextEdit:SetText would replace
-- everything in the note that looks like a variable.
function Update()
    if not saved then
        page, file = SELF:GetOption('Page'), SELF:GetOption('File')
        saved = SKIN:ReadTextFile(file) or ''
        showTab()
    end
    return saved
end

-- Called when the text field loses the focus
function Save()
    SKIN:Bang('!SetOption', 'NoteBox', 'Look', '')
    SKIN:Bang('!UpdateMeter', 'NoteBox')
    local text = SKIN:ReplaceVariables('[$Input]')
    if text ~= saved then
        local success, message = SKIN:WriteTextFile(file, text, 'UTF-8')
        if success then saved = text else print('The note could not be saved: ' .. message) end
        showTab()
    end
    SKIN:Bang('!Redraw')
end

-- Called for all pages when another one is chosen
function Show()
    local visible = SKIN:GetVariable('Page') == page
    SKIN:Bang(visible and '!ShowMeter' or '!HideMeter', 'Note' .. page)
    if visible then
        SKIN:Bang('!SetOption', 'TabBackground', 'X', SKIN:GetMeter('Tab' .. page):GetOption('X') - 13)
        SKIN:Bang('!UpdateMeter', 'TabBackground')
    end
    showTab()
end

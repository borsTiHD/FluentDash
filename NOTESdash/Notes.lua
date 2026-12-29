-- Loads and saves the note. This file has a UTF-8 BOM, so that Rainmeter treats it as Unicode (umlauts, emojis).

local FILE = 'Notes.txt'       -- in the folder of the skin, not part of the repository (.gitignore)

local saved                    -- content of the file

-- The value of the measure is the initial text of the text field. Setting it with !TextEdit:SetText would replace
-- everything in the note that looks like a variable.
function Update()
    saved = saved or SKIN:ReadTextFile(FILE) or ''
    return saved
end

-- Called when the text field loses the focus
function Save()
    local text = SKIN:ReplaceVariables('[$Input]')
    if text == saved then return end
    local success, message = SKIN:WriteTextFile(FILE, text, 'UTF-8')
    if success then saved = text else print('The note could not be saved: ' .. message) end
end

-- Opens the address of the text field in the default browser. Anything that is no web address is ignored.

function Open()
    local address = SKIN:ReplaceVariables('[$Input]'):match('^%s*(.-)%s*$')
    if not address:find('://', 1, true) then address = 'https://' .. address end
    if address:find('^https?://[%w%-]+%.[^%s"]+$') then
        SKIN:Bang('"' .. address .. '"')
        SKIN:Bang('!TextEdit:Clear', 'Address')
    end
end

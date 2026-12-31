-- Loads all skins, opens the details windows, hides and shows all parts and opens every page of the settings window.
-- At the end the details windows are closed on their own, the skins must not send anything to them any more.
-- Errors are found in the log of Rainmeter up to the line TEST DONE. Everything is found by itself: the skins in Skins.txt,
-- the parts in Settings.lua.

local PAGES = { 'Box2', 'Box3', 'Box4', 'Box5', 'Box6' }    -- tabs of the settings window, Box1 closes it

local folder
local files = {}               -- folder of a skin -> its .ini files
local details = {}             -- folders of the details windows
local parts = {}               -- { folder, measure with Toggle(), name }
local updates, layouts = 0, 1

local function config(name) return 'FrostDash\\' .. name end

local function command(name, measure, text) SKIN:Bang('!CommandMeasure', measure, text, config(name)) end

-- Pinned, otherwise they close as soon as they lose the focus
local function showDetails(open)
    for _, name in ipairs(details) do command(name, 'measureDetails', open and 'D.toggle(0, 0, 360) D.pin(true)' or 'D.close()') end
end

local function toggleParts()
    for _, part in ipairs(parts) do command(part[1], part[2], "Toggle('" .. part[3] .. "')") end
end

local function activate(number)
    for name, list in pairs(files) do
        if list[number] then SKIN:Bang('!ActivateConfig', config(name), list[number]) end
    end
end

function Initialize()
    folder = SKIN:GetVariable('CURRENTPATH')
    for line in io.lines(folder .. 'Skins.txt') do
        local name, file = line:match('^(.*)\\([^\\]+)$')
        if name:find('\\Details$') then details[#details + 1] = name
        else
            files[name] = files[name] or {}
            table.insert(files[name], file)
            layouts = math.max(layouts, #files[name])
        end
    end
    local settings = io.open(SKIN:GetVariable('SKINSPATH') .. 'FrostDash\\Settings\\Settings.lua', 'r')
    for name, measure, list in settings:read('*a'):gmatch("{ '(%w+)', '[%w_]+%.ini', '[^']*', '(measure%w+)', (%b{})") do
        for part in list:gmatch("'(%w+Show%w+)'") do parts[#parts + 1] = { name, measure, part } end
    end
    settings:close()
end

function Update()
    updates = updates + 1
    if updates == 1 then activate(1) end
    if updates == 4 then showDetails(true) end
    if updates == 9 then showDetails(false) end
    if updates == 5 or updates == 7 then toggleParts() end
    if PAGES[updates - 3] then command('Settings', 'measureSettings', "Click('" .. PAGES[updates - 3] .. "')") end
    -- Skins with several layouts
    local layout = (updates - 6) / 4
    if layout > 1 and layout <= layouts and layout % 1 == 0 then activate(layout) end
    local last = 10 + 4 * (layouts - 1)
    if updates == last then
        SKIN:Bang('!Log', 'DETAILS CLOSING')
        for _, name in ipairs(details) do SKIN:Bang('!DeactivateConfig', config(name)) end
    end
    if updates == last + 1 then SKIN:Bang('!Log', 'DETAILS CLOSED') end
    if updates == last + 3 then
        local file = io.open(folder .. 'Results.txt', 'w')
        file:write('parts ', #parts, '\ndetails ', #details, '\nDONE')
        file:close()
        SKIN:Bang('!Log', 'TEST DONE')
        SKIN:Bang('!Quit')
    end
end

-- Settings window of all skins. It opens with the context menu of a skin (Snap.inc).
--
-- Everything is saved in UserSettings.inc (UserSettings.lua), which Variables.inc includes at its end. A value that is the same
-- as in Variables.inc is not saved. This file has a UTF-8 BOM, so that Rainmeter treats it as Unicode (place of the weather, °).
--
-- The window has a pool of meters (Pool.inc): Box<n> = shapes that can be clicked, Text<n> = texts. A page takes as many
-- as it needs with box() and text(), draw() hides the rest. A new setting only needs a line in PAGES or SKINS.

local WIDTH, LEFT, RIGHT = 600, 20, 580
local BOXES, TEXTS = 70, 90    -- meters in Pool.inc
local DELAY = 900              -- the skins are refreshed this long after the last click (milliseconds)

local WHITE, DIM, DARK = '255,255,255', '255,255,255,130', '20,20,20'
local OFF, ON, OVER = '255,255,255,22', '255,255,255,75', '255,255,255,45'

local STYLES = { 'Acrylic', 'Tinted', 'Clear', 'Solid', 'Gradient', 'Outline', 'None' }
local COLORED = { Tinted = true, Clear = true, Solid = true, Gradient = true }     -- styles that use BackgroundColor
local SIDES = { 'Left', 'Top', 'Right', 'Bottom' }           -- BackgroundBorder
local CORNERS = {              -- BackgroundCorners, the files in @Resources\Background\Corners without Square
    { 'Round', 'Round corners' }, { 'Soft', 'Round corners with a smaller shadow' }, { 'Small', 'Slightly round corners with a smaller shadow' },
}
local LINES = {                -- BackgroundLineColor
    { 'White', '255,255,255' }, { 'Gray', '130,130,140' }, { 'Teal', '0,150,136' }, { 'Blue', '86,119,252' },
    { 'Purple', '156,39,176' }, { 'Pink', '233,30,99' }, { 'Orange', '255,152,0' }, { 'Green', '45,210,85' },
}
local COLORS = {               -- BackgroundColor, BackgroundColor2
    { 'Graphite', '24,24,30', '62,48,92' },   { 'Black', '0,0,0', '44,44,50' },
    { 'Midnight', '14,22,44', '32,60,110' },  { 'Ocean', '8,36,48', '14,86,102' },
    { 'Forest', '14,34,26', '36,84,58' },     { 'Wine', '44,14,26', '104,32,56' },
    { 'Plum', '36,18,52', '96,44,120' },      { 'Ember', '44,22,12', '118,58,24' },
}

local GRAPHS = {               -- GraphStyle, tooltip. Every style has its preview (Preview<n> in Pool.inc)
    { 'Area', 'Curves with a filled area' }, { 'Line', 'Glowing curves' }, { 'Bars', 'Columns, a second value is a curve' },
    { 'Classic', 'Thin lines with every single value' },
}
local GRAPH_SKINS = { 'CPUdash', 'GPUdash', 'RAMdash', 'NETWORKdash', 'COOLINGdash', 'SSDdash' }
local GRAPH_COLOR_NAMES = { 'GraphColor1', 'GraphColor1High', 'GraphColor2', 'GraphColor2High' }
local GRAPH_COLORS = {         -- name and the values of GRAPH_COLOR_NAMES. The two colors can be told apart by the color-blind.
    { 'Aurora', '45,224,200', '70,210,245', '166,132,255', '196,90,255' },
    { 'Sunset', '255,178,36', '255,110,60', '255,95,158', '200,90,250' },
    { 'Neon', '163,230,53', '45,224,160', '213,107,255', '255,90,170' },
    { 'Fire', '255,138,61', '255,80,90', '77,171,255', '120,120,255' },
    { 'Candy', '255,140,200', '255,120,150', '80,150,255', '80,120,255' },
    { 'Gold', '255,200,60', '255,150,40', '120,170,255', '90,120,255' },
    { 'White', '255,255,255', '255,255,255', '150,150,165', '150,150,165' },
    { 'Classic', '149,255,242', '149,255,242', '172,109,248', '172,109,248' },
}

-- folder, file, name, measure whose script has Toggle(), parts (name in UserSettings.inc, text), details = has a details window
local SKINS = {
    { 'CPUdash', 'CPUdash.ini', 'CPU', 'measureCPUscript', { 'CPUShowCores', 'Cores', 'CPUShowTop', 'Top programs' }, details = true },
    { 'GPUdash', 'GPUdash.ini', 'GPU', 'measureParts', { 'GPUShowTemps', 'Temperatures', 'GPUShowEngines', 'Engines', 'GPUShowGraph', 'Graph', 'GPUShowTop', 'Top programs' }, details = true },
    { 'RAMdash', 'RAMdash.ini', 'RAM', 'measureParts', { 'RAMShowGraph', 'Graph', 'RAMShowTop', 'Top programs' }, details = true },
    { 'NETWORKdash', 'NETdash.ini', 'Network', 'measureParts', { 'NETShowStatus', 'Connection', 'NETShowAddresses', 'IP addresses', 'NETShowGraph', 'Graph' }, details = true },
    { 'COOLINGdash', 'COOLINGdash.ini', 'Cooling', 'measureCooling', { 'CoolingShowTemps', 'Temperatures', 'CoolingShowFans', 'Fans' }, details = true },
    { 'SSDdash', 'SSDdash.ini', 'Drives', 'measureDrives', { 'SSDShowNames', 'Names', 'SSDShowTemps', 'Temperatures', 'SSDShowActivity', 'Activity' }, details = true,
        -- In the order of Rainmeter, it saves the active file as its number
        layouts = { 'SSDdash.ini', 'One column', 'SSDdash_wide.ini', 'Circles', 'SSDdash_wide_tiles.ini', 'Three columns' } },
    { 'DATEdash', 'DATEdash.ini', 'Date and time', 'measureParts', { 'DateShowWeek', 'Week' } },
    { 'WEATHERdash', 'WEATHERdash.ini', 'Weather', 'measureParts', { 'WeatherShowHours', '24 hours', 'WeatherShowDays', '7 days' } },
    { 'MUSICdash', 'MUSICdash.ini', 'Music' },
    { 'BATTERYdash', 'BATTERYdash.ini', 'Batteries' },
    { 'NOTESdash', 'NOTESdash.ini', 'Notes' },
}

-- Value of Font, name. The files are in @Resources\Fonts, Bahnschrift and Segoe UI Variable are part of Windows
local FONTS = { 'Bahnschrift', 'Bahnschrift', 'Segoe UI Variable Display', 'Segoe UI', 'Inter', 'Inter', 'Inter Display', 'Inter Display', 'Figtree', 'Figtree' }
local FONT_SHIFT = { Bahnschrift = { 0.215, 0.08 } }  -- FontShift and FontShiftCenter in Variables.inc, 0 for all others
local SF_PRO = 'Fonts\\SF-Pro-Display-Regular.otf'   -- not part of the project, only listed if the user has the file

-- Buttons at the bottom of every page: text, address, tooltip. The credit to the original has to stay.
local LINKS = {
    { 'FrostDash by borsTiHD', 'https://github.com/borsTiHD/FrostDash', 'Opens FrostDash on GitHub' },
    { 'Based on FluentDash by maze404', 'https://github.com/maze404/FluentDash', 'Opens the original by maze404 (formerly Mazeby) on GitHub' },
}

local RELEASES = 'https://github.com/borsTiHD/FrostDash/releases'

-- skins = folders that are refreshed after a change, 'all' or a function that applies the value. also(value) = more variables to save
local GENERAL = {
    { 'Font', 'Font', choice = FONTS, skins = 'all', also = function(font)
        local shift = FONT_SHIFT[font] or { 0, 0 }
        return { FontShift = shift[1], FontShiftCenter = shift[2] }
    end },
    { 'Snap', 'Keep a fixed distance between the skins', snap = true },
    { 'SnapGap', 'Distance between the skins', min = 0, max = 60, step = 4, unit = ' px',
        skins = function(value) SKIN:Bang('!SetVariableGroup', 'SnapGap', value, 'FrostDash') end },
    { 'SkinUpdate', 'Update the skins every', min = 1000, max = 10000, step = 1000, fine = 500, skins = 'all',
        show = function(value) return string.format('%g s', value / 1000) end },
    { 'FritzBox', 'Values of the FRITZ!Box in the network skin', switch = true, skins = { 'NETWORKdash' } },
    { 'WeatherPlace', 'Place of the weather', place = true },
    { 'WeatherUnit', 'Unit of the weather', choice = { 'C', 'Celsius', 'F', 'Fahrenheit' }, skins = { 'WEATHERdash' } },
    { 'NotesHeight', 'Height of the notes', min = 140, max = 800, step = 20, fine = 4, unit = ' px', skins = { 'NOTESdash' } },
    { 'BatteryCheckRate', 'Check the batteries every', min = 5, max = 300, step = 15, fine = 5, skins = { 'BATTERYdash' },
        show = function(value, get) return string.format('%g s', value * get('SkinUpdate') / 1000) end },
}

-- Name of the variables without YellowStarts and RedStarts. falling = yellow is above red
local LIMITS = {
    { '', 'Load of CPU, GPU and RAM', '%', skins = { 'CPUdash', 'GPUdash', 'RAMdash' } },
    { 'CPUTemp', 'CPU', '°', skins = { 'CPUdash', 'COOLINGdash' } },
    { 'GPUTemp', 'GPU', '°', skins = { 'GPUdash', 'COOLINGdash' } },
    { 'GPUHotTemp', 'GPU hot spot and VRAM', '°', skins = { 'GPUdash', 'COOLINGdash' } },
    { 'RAMTemp', 'RAM', '°', skins = { 'RAMdash', 'COOLINGdash' } },
    { 'SSDTemp', 'SSD', '°', skins = { 'SSDdash', 'COOLINGdash' } },
    { 'HDDTemp', 'Hard disk', '°', skins = { 'SSDdash', 'COOLINGdash' } },
    { 'BoardTemp', 'Mainboard', '°', skins = { 'COOLINGdash' } },
    { 'SystemTemp', 'Inside the case', '°', skins = { 'COOLINGdash' } },
    { 'CoolantTemp', 'Coolant', '°', skins = { 'COOLINGdash' } },
    { 'Drive', 'Used space of a drive', '%', skins = { 'SSDdash' } },
    { 'Battery', 'Charge of a battery', '%', skins = { 'BATTERYdash' }, falling = true },
}

local P, U, H, V
local root, rootConfig
local defaults, user = {}, {}  -- values of Variables.inc and UserSettings.inc
local active = {}              -- folder -> number of the active .ini file, nil if the skin is not loaded
local page = 1
local boxes, texts = {}, 0     -- used meters of the page, boxes = what a click does
local pending, clicks = {}, 0  -- folders that have to be refreshed, clicks that are not applied yet
local previews                 -- graphs of the page Graphs, one per style
local confirm = false          -- the reset button was clicked once
local installed, latest        -- versions, see Version.lua. installed is nil in a working copy of the repository
local checked = false          -- GitHub has answered or could not be reached

---------------------------------------------------------------- Files

local function get(name) return user[name] or defaults[name] or '' end
local function number(name) return tonumber(get(name)) or 0 end

-- values: name -> new value, nothing is saved that is the same as in Variables.inc. false = back to Variables.inc
local function save(values)
    local changes = {}
    for name, value in pairs(values) do
        value = value and tostring(value)
        user[name] = value and value ~= defaults[name] and value or nil
        changes[name] = user[name] or false
    end
    -- Variables.inc has already used its own BackgroundStyle for this one, so it has to follow in UserSettings.inc
    if not user.DetailsBackgroundStyle then changes.DetailsBackgroundStyle = user.BackgroundStyle and defaults.DetailsBackgroundStyle or false end
    U.save(changes)
end

-- Rainmeter saves in Rainmeter.ini which skins are loaded
local function readActive()
    active = {}
    local section = H.rainmeterIni()
    if not section then return end
    for _, skin in ipairs(SKINS) do
        local index = tonumber((section(rootConfig .. '\\' .. skin[1]) or ''):match('\nActive=(%d+)'))
        if index and index > 0 then active[skin[1]] = index end
    end
end

---------------------------------------------------------------- Applying

local function skinOf(folder)
    for _, skin in ipairs(SKINS) do if skin[1] == folder then return skin end end
end

local function config(folder) return rootConfig .. '\\' .. folder end

-- Several clicks in a row only refresh the skins once
local function refreshLater(skins)
    if skins == 'all' then pending.all = true else
        for _, folder in ipairs(skins) do pending[folder] = true end
    end
    clicks = clicks + 1
    SKIN:Bang('[!Delay ' .. DELAY .. '][!CommandMeasure measureSettings "Apply()"]')
end

function Apply()
    clicks = clicks - 1
    if clicks > 0 then return end
    readActive()
    -- The details window first, the skin sends its values to it after the refresh
    if pending.all then
        SKIN:Bang('!RefreshGroup', 'FrostDetails')
        SKIN:Bang('!RefreshGroup', 'FrostDash')
    else
        for folder in pairs(pending) do
            if active[folder] then
                if skinOf(folder).details then SKIN:Bang('!Refresh', config(folder) .. '\\Details') end
                SKIN:Bang('!Refresh', config(folder))
            end
        end
    end
    pending = {}
end

-- skins = see GENERAL, nil: nothing has to be refreshed
local function change(values, skins)
    save(values)
    if type(skins) == 'function' then
        for _, value in pairs(values) do skins(value) end
    elseif skins then refreshLater(skins) end
end

local function togglePart(skin, part)
    -- The skin saves it itself and moves its meters
    SKIN:Bang('!CommandMeasure', skin[4], "Toggle('" .. part .. "')", config(skin[1]))
end

local function load(skin, file)
    SKIN:Bang('!ActivateConfig', config(skin[1]), file)
end

local function toggleSkin(skin)
    if active[skin[1]] then
        if skin.details then SKIN:Bang('!DeactivateConfig', config(skin[1]) .. '\\Details') end
        SKIN:Bang('!DeactivateConfig', config(skin[1]))
    else
        load(skin, skin[2])
    end
end

---------------------------------------------------------------- Drawing

local function set(meter, option, value) H.set(meter, option, value) end

-- align: Left, Center or Right. y is the center of the line.
local function text(x, y, value, options)
    options = options or {}
    texts = texts + 1
    local meter = 'Text' .. texts
    set(meter, 'X', x)
    set(meter, 'Y', y)
    set(meter, 'Text', value)
    set(meter, 'StringAlign', (options.align or 'Left') .. 'Center')
    set(meter, 'FontColor', options.color or WHITE)
    set(meter, 'FontSize', options.size or 10)
    -- This window is not refreshed when the font changes
    set(meter, 'FontFace', get('Font'))
    set(meter, 'TransformationMatrix', '1;0;0;1;0;' .. (options.size or 10) * number('FontShiftCenter'))
end

-- shapes(over) returns the shapes of the box, over = the mouse is over it. y is the center of the line.
local function box(x, y, w, h, shapes, options)
    local meter = 'Box' .. #boxes + 1
    boxes[#boxes + 1] = { shapes = shapes, click = options.click, wheel = options.wheel }
    set(meter, 'X', x)
    set(meter, 'Y', y - h / 2)
    set(meter, 'ToolTipText', options.tip or '')
    Hover(meter, false)
end

local function rounded(w, h, radius, fill) return string.format('Rectangle 0,0,%d,%d,%d | Fill Color %s | StrokeWidth 0', w, h, radius, fill) end

-- fill = the button has this color and a dark text
local function button(x, y, w, h, label, selected, click, options)
    options = options or {}
    local fill = options.fill
    box(x, y, w, h, function(over) return { rounded(w, h, 6, over and (fill and WHITE or OVER) or fill or selected and ON or OFF) } end,
        { click = click, tip = options.tip })
    text(x + w / 2, y, label, { align = 'Center', size = 9, color = fill and DARK or (selected or options.bright) and WHITE or DIM })
end

local function widthOf(label) return math.floor(#label * 6.2 + 22) end

-- Buttons next to each other, only one is selected. Returns the right edge.
local function choice(x, y, list, current, pick)
    for i = 1, #list, 2 do
        local value, w = list[i], widthOf(list[i + 1])
        button(x, y, w, 24, list[i + 1], value == current, function() pick(value) end)
        x = x + w + 6
    end
    return x - 6
end

-- Same, but aligned to the right edge
local function choiceRight(y, list, current, pick)
    local w = -6
    for i = 2, #list, 2 do w = w + widthOf(list[i]) + 6 end
    choice(RIGHT - w, y, list, current, pick)
end

local function switch(x, y, on, click)
    box(x, y, 34, 18, function(over)
        return { rounded(34, 18, 9, on and H.var('GreenColor') or over and ON or OVER),
            string.format('Ellipse %d,9,7 | Fill Color %s | StrokeWidth 0', on and 25 or 9, WHITE) }
    end, { click = click })
end

-- change(steps, fine) is called with 1 or -1. The width is 116.
local function stepper(x, y, label, changeBy, labelColor)
    local function wheel(steps) changeBy(steps, true) end
    for _, direction in ipairs({ -1, 1 }) do
        box(direction < 0 and x or x + 90, y, 26, 24, function(over)
            return { rounded(26, 24, 6, over and OVER or OFF), 'Rectangle 8,11.25,10,1.5 | Fill Color ' .. WHITE .. ' | StrokeWidth 0',
                direction > 0 and 'Rectangle 12.25,7,1.5,10 | Fill Color ' .. WHITE .. ' | StrokeWidth 0' }
        end, { click = function() changeBy(direction) end, wheel = wheel, tip = 'Mouse wheel for small steps' })
    end
    text(x + 58, y, label, { align = 'Center', color = labelColor })
end

local function limited(value, low, high) return math.max(low, math.min(high, value)) end

---------------------------------------------------------------- Pages

local draw

-- A page returns its lower edge
local function pageSkins(y)
    for _, skin in ipairs(SKINS) do
        local on = active[skin[1]]
        switch(LEFT, y, on ~= nil, function()
            toggleSkin(skin)
        end)
        text(LEFT + 46, y, skin[3], { color = on and WHITE or DIM })
        if on then
            local x, parts = 176, skin[5] or {}
            for i = 1, #parts, 2 do
                local w = widthOf(parts[i + 1])
                button(x, y, w, 24, parts[i + 1], P.shown(parts[i]), function() togglePart(skin, parts[i]) end, { tip = 'Show or hide' })
                x = x + w + 6
            end
            if skin.layouts then
                y = y + 30
                text(LEFT + 46, y, 'Layout', { color = DIM, size = 9 })
                choice(176, y, skin.layouts, skin.layouts[on * 2 - 1], function(file) load(skin, file) end)
            end
        end
        y = y + 34
    end
    return y - 34
end

local function pageBackground(y)
    local style, details = get('BackgroundStyle'), get('DetailsBackgroundStyle')
    if details == '#BackgroundStyle#' then details = 'Same' end

    -- A style of the user is not in the list, but it is shown while it is selected
    local function list(current, first)
        local result, known = first or {}, current == 'Same'
        for _, name in ipairs(STYLES) do
            result[#result + 1], result[#result + 2] = name, name
            known = known or name == current
        end
        if not known then result[#result + 1], result[#result + 2] = current, current end
        return result
    end

    text(LEFT, y, 'Skins')
    choice(LEFT, y + 28, list(style), style, function(name) change({ BackgroundStyle = name }, 'all') end)
    y = y + 72
    text(LEFT, y, 'Details windows')
    text(LEFT + 112, y, 'They open in front of other programs. Clear, Outline and None are hard to read there.', { color = DIM, size = 8 })
    choice(LEFT, y + 28, list(details, { 'Same', 'Same' }), details, function(name)
        change({ DetailsBackgroundStyle = name == 'Same' and '#BackgroundStyle#' or name }, 'all')
    end)
    y = y + 72

    -- Round corners always have the line on all sides, so the sides are only for square ones
    text(LEFT, y, 'Border')
    local corners, border = get('BackgroundCorners'), get('BackgroundBorder')
    local square = corners == 'Square'
    local line = get('BackgroundLine') == '0' and 'None' or get('BackgroundLineColor')
    local windows = line == '' or line == 'None'      -- the skin only draws the line of square corners if it has a color
    text(LEFT + 112, y, style == 'None' and 'The style None has no border.'
        or (style == 'Clear' or style == 'Outline') and windows and 'Square corners of ' .. style .. ' need a color of the line.'
        or square and border == 'Bottom' and line == '' and 'Windows does not draw the bottom alone, add another side or a color.'
        or 'Round, Soft and Small have a line on all sides. The others have square corners.', { color = DIM, size = 8 })
    local sides, count = {}, 0
    for _, side in ipairs(SIDES) do
        sides[side] = square and (border == 'All' or border:find(side, 1, true) ~= nil)
        if sides[side] then count = count + 1 end
    end
    local x = LEFT
    for _, c in ipairs(CORNERS) do
        button(x, y + 28, widthOf(c[1]), 24, c[1], corners == c[1], function() change({ BackgroundCorners = c[1] }, 'all') end, { tip = c[2] })
        x = x + widthOf(c[1]) + 6
    end
    local current = square and (count == #SIDES and 'All' or count == 0 and 'None')
    x = choice(x + 16, y + 28, { 'All', 'All', 'None', 'None' }, current, function(name)
        change({ BackgroundCorners = 'Square', BackgroundBorder = name }, 'all')
    end) + 6
    for _, side in ipairs(SIDES) do
        button(x, y + 28, widthOf(side), 24, side, sides[side], function()
            local list = {}
            for _, name in ipairs(SIDES) do
                if sides[name] ~= (name == side) then list[#list + 1] = name end
            end
            change({ BackgroundCorners = 'Square', BackgroundBorder = #list == #SIDES and 'All' or #list == 0 and 'None' or table.concat(list, ' | ') }, 'all')
        end, { tip = 'Line and shadow on this side' })
        x = x + widthOf(side) + 6
    end
    y = y + 72

    text(LEFT, y, 'Line')
    text(LEFT + 112, y, style == 'Outline' and line == 'None' and 'Outline always has a line.'
        or square and 'Square corners only have a shadow with Default.'
        or 'The shadow stays without the line.', { color = DIM, size = 8 })
    local function pickLine(value)
        -- None keeps the color
        change(value == 'None' and { BackgroundLine = 0 } or { BackgroundLine = 1, BackgroundLineColor = value }, 'all')
    end
    x = choice(LEFT, y + 28, { '', 'Default', 'None', 'None' }, line, pickLine) + 22
    local colors, known = { unpack(LINES) }, windows
    for _, c in ipairs(LINES) do known = known or line == c[2] end
    if not known then colors[#colors + 1] = { 'Your color', line } end
    for _, c in ipairs(colors) do
        box(x, y + 28, 26, 24, function(over)
            return { string.format('Rectangle 1,1,24,22,6 | Fill Color 0,0,0,1 | StrokeWidth 2 | Stroke Color %s', line == c[2] and WHITE or over and OVER or '0,0,0,1'),
                string.format('Rectangle 5,5,16,14,3 | Fill Color %s | StrokeWidth 0', c[2]) }
        end, { click = function() pickLine(c[2]) end, tip = c[1] })
        x = x + 32
    end
    y = y + 72

    local used = COLORED[style] or COLORED[details]
    text(LEFT, y, 'Color')
    text(LEFT + 112, y, used and 'The second color is for Gradient.' or 'Used by Tinted, Clear, Solid and Gradient.', { color = DIM, size = 8 })
    for i, c in ipairs(COLORS) do
        local x = LEFT + (i - 1) * 71
        local selected = get('BackgroundColor') == c[2] and get('BackgroundColor2') == c[3]
        box(x, y + 38, 63, 40, function(over)
            return { string.format('Rectangle 1,1,61,38,6 | Fill LinearGradient Colors | StrokeWidth %d | Stroke Color %s', selected and 2 or 1,
                selected and WHITE or over and '255,255,255,160' or '255,255,255,60'), gradient = '225 | ' .. c[2] .. ' ; 0.0 | ' .. c[3] .. ' ; 1.0' }
        end, { click = function() change({ BackgroundColor = c[2], BackgroundColor2 = c[3] }, used and 'all' or nil) end })
        text(x + 31, y + 70, c[1], { align = 'Center', size = 8, color = selected and WHITE or DIM })
    end
    return y + 74
end

-- Made-up values for the previews: the load of a CPU and its memory
local function makePreviews()
    previews = {}
    local now, burst, load = {}, 0, 20
    -- Everything of the skin except its measures
    local skin = setmetatable({ GetMeasure = function(_, name)
        return { GetValue = function() return now[name] end, GetMinValue = function() return 0 end, GetMaxValue = function() return 100 end }
    end }, { __index = function(_, name) return function(_, ...) return SKIN[name](SKIN, ...) end end })
    for i in ipairs(GRAPHS) do previews[i] = dofile(SKIN:GetVariable('@') .. 'Graph\\Graph.lua')(skin, 'Preview' .. i) end
    for n = 1, 150 do
        local wave = math.sin(n * 0.9) + math.sin(n * 2.3)
        load = load + ((n % 60 > 34 and 84 or 22 + 8 * math.sin(n / 9)) - load) * 0.3 + wave * 1.8
        now = { load = load, memory = 48 + 9 * math.sin(n / 26) + wave * 0.4 }
        for _, G in ipairs(previews) do G.sample() end
    end
end

-- The skins draw their graphs in the new style without a refresh, so their history is kept
local function applyStyle(name)
    for _, folder in ipairs(GRAPH_SKINS) do
        if active[folder] then
            local command = "G.style('" .. name .. "')"
            if folder ~= 'COOLINGdash' and folder ~= 'SSDdash' then SKIN:Bang('!CommandMeasure', 'measureGraphs', command, config(folder)) end
            SKIN:Bang('!CommandMeasure', 'measureDetails', 'D.graphs.style(\'' .. name .. '\')', config(folder) .. '\\Details')
        end
    end
end

local function pageGraphs(y)
    text(LEFT, y, 'Style')
    text(LEFT + 112, y, 'For all graphs in the skins and the details windows.', { color = DIM, size = 8 })
    for i, g in ipairs(GRAPHS) do
        local x, selected = LEFT + (i - 1) * 142, get('GraphStyle') == g[1]
        box(x, y + 45, 134, 54, function(over)
            return { string.format('Rectangle 1,1,132,52,7 | Fill Color 0,0,0,1 | StrokeWidth %d | Stroke Color %s', selected and 2 or 1,
                selected and WHITE or over and '255,255,255,160' or '255,255,255,40') }
        end, { click = function() change({ GraphStyle = g[1] }, applyStyle) end, tip = g[2] })
        set('Preview' .. i, 'X', x + 4)
        set('Preview' .. i, 'Y', y + 22)
        text(x + 67, y + 85, g[1], { align = 'Center', size = 9, color = selected and WHITE or DIM })
    end
    y = y + 122

    text(LEFT, y, 'Colors')
    text(LEFT + 112, y, 'First and second value. Cores and temperatures stay green, yellow and red.', { color = DIM, size = 8 })
    local current, list, known = {}, { unpack(GRAPH_COLORS) }, false
    for i, name in ipairs(GRAPH_COLOR_NAMES) do current[i] = get(name) end
    for _, c in ipairs(list) do known = known or table.concat(c, ';', 2) == table.concat(current, ';') end
    if not known then list[#list + 1] = { 'Your colors', unpack(current) } end
    for i, c in ipairs(list) do
        local x, top = LEFT + (i - 1) % 8 * 71, y + 38 + math.floor((i - 1) / 8) * 66
        local selected = table.concat(c, ';', 2) == table.concat(current, ';')
        box(x, top, 63, 40, function(over)
            return { string.format('Rectangle 1,1,61,38,6 | Fill LinearGradient Colors | StrokeWidth %d | Stroke Color %s', selected and 2 or 1,
                selected and WHITE or over and '255,255,255,160' or '255,255,255,60'),
                gradient = string.format('180 | %s ; 0.0 | %s ; 0.5 | %s ; 0.5 | %s ; 1.0', c[2], c[3], c[4], c[5]) }
        end, { click = function()
            local values = {}
            for n, name in ipairs(GRAPH_COLOR_NAMES) do values[name] = c[n + 1] end
            change(values, GRAPH_SKINS)
        end })
        text(x + 31, top + 32, c[1], { align = 'Center', size = 8, color = selected and WHITE or DIM })
    end
    for _, G in ipairs(previews) do G.colors(current) end
    return y + 74 + math.floor((#list - 1) / 8) * 66
end

local function pageGeneral(y)
    for _, s in ipairs(GENERAL) do
        local name = s[1]
        text(LEFT, y, s[2])
        if s.snap then
            switch(RIGHT - 34, y, P.shown('Snap'), function() P.toggle('Snap') end)
        elseif s.place then
            local label = get(name) ~= '' and get(name) or 'Choose'
            if active.WEATHERdash then
                button(RIGHT - widthOf(label), y, widthOf(label), 24, label, true, function()
                    SKIN:Bang('!CommandMeasure', 'measureWeather', 'OpenSearch(true)', config('WEATHERdash'))
                end, { tip = 'Opens the search in the weather skin' })
            else
                text(RIGHT, y, label, { align = 'Right', color = DIM })
            end
        elseif s.switch then
            switch(RIGHT - 34, y, get(name) ~= '0', function() change({ [name] = get(name) ~= '0' and 0 or 1 }, s.skins) end)
        elseif s.choice then
            choiceRight(y, s.choice, get(name), function(value)
                local values = s.also and s.also(value) or {}
                values[name] = value
                change(values, s.skins)
            end)
        else
            stepper(RIGHT - 116, y, s.show and s.show(number(name), number) or get(name) .. s.unit, function(steps, fine)
                change({ [name] = limited(number(name) + steps * (fine and s.fine or fine and 1 or s.step), s.min, s.max) }, s.skins)
            end)
        end
        y = y + 34
    end
    return y - 34
end

local function pageLimits(y)
    text(LEFT, y, 'From these values on, a value is shown in yellow or red.', { color = DIM, size = 9 })
    y = y + 32
    for _, limit in ipairs(LIMITS) do
        local names = { limit[1] .. 'YellowStarts', limit[1] .. 'RedStarts' }
        text(LEFT, y, limit[2])
        for i, name in ipairs(names) do
            stepper(RIGHT - 116 - (2 - i) * 136, y, get(name) .. limit[3], function(steps, fine)
                -- Yellow and red never change places
                local low, high = 0, limit[3] == '%' and 100 or 120
                local other = number(names[3 - i])
                if (i == 1) == not limit.falling then high = other - 1 else low = other + 1 end
                change({ [name] = limited(number(name) + steps * (fine and 1 or 5), low, high) }, limit.skins)
            end, H.var(i == 1 and 'YellowColor' or 'RedColor'))
        end
        y = y + 32
    end
    return y - 32
end

local function resetPage(names, withSnap)
    local values = {}
    for _, name in ipairs(names) do values[name] = false end
    save(values)
    if withSnap and not P.shown('Snap') then P.toggle('Snap') end
    if withSnap then SKIN:Bang('!SetVariableGroup', 'SnapGap', get('SnapGap'), 'FrostDash') end
    refreshLater('all')
end

local PAGES = {
    { 'Skins', pageSkins },
    { 'Background', pageBackground, reset = function() resetPage({ 'BackgroundStyle', 'DetailsBackgroundStyle', 'BackgroundCorners', 'BackgroundBorder', 'BackgroundLine', 'BackgroundLineColor', 'BackgroundColor', 'BackgroundColor2' }) end },
    { 'Graphs', pageGraphs, reset = function() resetPage({ 'GraphStyle', unpack(GRAPH_COLOR_NAMES) }) end },
    { 'General', pageGeneral, reset = function()
        local names = { 'FontShift', 'FontShiftCenter' }
        for _, s in ipairs(GENERAL) do if not s.place then names[#names + 1] = s[1] end end
        resetPage(names, true)
    end },
    { 'Limits', pageLimits, reset = function()
        local names = {}
        for _, limit in ipairs(LIMITS) do names[#names + 1], names[#names + 2] = limit[1] .. 'YellowStarts', limit[1] .. 'RedStarts' end
        resetPage(names)
    end },
}

-- Installed version in the title line, with a colored button if there is an update
local function drawVersion(right, y)
    local function link(label, address, options)
        local w = widthOf(label)
        button(right - w, y, w, 24, label, false, function() SKIN:Bang('["' .. address .. '"]') end, options)
        return right - w
    end
    if installed and latest and V.newer(latest, installed) then
        local x = link('Update to ' .. latest, RELEASES .. '/latest', { fill = H.var('GreenColor'), tip = 'Opens the new release on GitHub' })
        text(x - 12, y, 'Version ' .. installed, { align = 'Right', size = 9, color = DIM })
    else
        link(not installed and 'Development version' or 'Version ' .. installed .. (latest and ', up to date' or ''), RELEASES,
            { tip = (installed and checked and not latest and 'The check for updates failed. ' or '') .. 'Opens the releases on GitHub' })
    end
end

function draw()
    boxes, texts = {}, 0
    text(LEFT, 32, 'SETTINGS', { size = 15, color = DIM })
    box(RIGHT - 24, 32, 24, 24, function(over)
        return { rounded(24, 24, 6, over and OVER or '0,0,0,1'), 'Line 8,8,16,16 | StrokeWidth 1.5 | Stroke Color ' .. WHITE,
            'Line 16,8,8,16 | StrokeWidth 1.5 | Stroke Color ' .. WHITE }
    end, { click = function() SKIN:Bang('[!Delay 10][!DeactivateConfig]') end, tip = 'Close' })
    for i, p in ipairs(PAGES) do
        button(LEFT + (i - 1) * 113.5, 70, 106, 28, p[1], i == page, function() page = i end, { bright = true })
    end
    drawVersion(RIGHT - 34, 32)

    local bottom = PAGES[page][2](116) + 42
    local reset = PAGES[page].reset
    if reset then
        button(LEFT, bottom, 150, 24, confirm and 'Click again to reset' or 'Reset this page', confirm, function()
            if confirm then reset() end
            confirm = not confirm
        end)
    end
    text(RIGHT - 142, bottom, 'Sensors, network and more:', { color = DIM, size = 8, align = 'Right' })
    button(RIGHT - 130, bottom, 130, 24, 'Open Variables.inc', false, function()
        SKIN:Bang('["' .. SKIN:GetVariable('CONFIGEDITOR') .. '" "' .. root .. 'Variables.inc"]')
    end)
    bottom = bottom + 34
    for i, link in ipairs(LINKS) do
        button(LEFT + (i - 1) * 284, bottom, 276, 24, link[1], false, function() SKIN:Bang('["' .. link[2] .. '"]') end, { tip = link[3] })
    end

    -- Hidden meters go to the top, otherwise they would keep the window large
    for i = 1, BOXES do
        local meter = 'Box' .. i
        if i > #boxes then
            set(meter, 'X', 0)
            set(meter, 'Y', 0)
        end
        set(meter, 'Hidden', i > #boxes and 1 or 0)
    end
    for i = texts + 1, TEXTS do
        set('Text' .. i, 'X', 0)
        set('Text' .. i, 'Y', 0)
        set('Text' .. i, 'Text', '')
    end
    for i in ipairs(GRAPHS) do
        local visible = PAGES[page][2] == pageGraphs
        if not visible then
            set('Preview' .. i, 'X', 0)
            set('Preview' .. i, 'Y', 0)
        end
        set('Preview' .. i, 'Hidden', visible and 0 or 1)
    end
    SKIN:Bang('!SetVariable', 'BackgroundHeight', bottom + 26)
    SKIN:Bang('!UpdateMeter', '*')
    -- The position of the previews has to be known
    for i, g in ipairs(GRAPHS) do previews[i].style(g[1]) end
    SKIN:Bang('!Redraw')
end

---------------------------------------------------------------- Mouse

function Hover(meter, over, redraw)
    local item = boxes[tonumber(meter:match('%d+'))]
    if not item then return end
    local shapes = item.shapes(over)
    set(meter, 'Colors', shapes.gradient or '')
    for i = 1, 3 do set(meter, i == 1 and 'Shape' or 'Shape' .. i, shapes[i] or '') end
    if redraw then
        SKIN:Bang('!UpdateMeter', meter)
        SKIN:Bang('!Redraw')
    end
end

function Click(meter)
    local item = boxes[tonumber(meter:match('%d+'))]
    if not item then return end
    local before = confirm
    item.click()
    if before then confirm = false end
    Reload()
end

function Wheel(meter, steps)
    local item = boxes[tonumber(meter:match('%d+'))]
    if item and item.wheel then
        item.wheel(steps)
        Reload()
    end
end

---------------------------------------------------------------- Start

-- Also when the window gets the focus, something may have been changed somewhere else
function Reload()
    defaults, user = U.readFile(root .. 'Variables.inc') or defaults, U.read()
    -- Written by save() together with BackgroundStyle
    if user.DetailsBackgroundStyle == defaults.DetailsBackgroundStyle then user.DetailsBackgroundStyle = nil end
    P.read()
    readActive()
    draw()
end

-- The answer of GitHub, empty if it could not be reached
function ReadLatest()
    latest, checked = V.latest(SKIN:GetMeasure('measureLatest'):GetStringValue()), true
    draw()
end

function Initialize()
    H = dofile(SKIN:GetVariable('@') .. 'Helpers.lua')(SKIN)
    U = dofile(SKIN:GetVariable('@') .. 'UserSettings.lua')(SKIN)
    P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)
    V = dofile(SKIN:GetVariable('CURRENTPATH') .. 'Version.lua')
    makePreviews()
    root, rootConfig = SKIN:GetVariable('ROOTCONFIGPATH'), SKIN:GetVariable('ROOTCONFIG')
    local file = io.open(SKIN:GetVariable('@') .. SF_PRO, 'rb')
    if file then
        file:close()
        FONTS[#FONTS + 1], FONTS[#FONTS + 2] = 'SF Pro Display', 'SF Pro'
    end
    file = io.open(SKIN:GetVariable('CURRENTPATH') .. SKIN:GetVariable('CURRENTFILE'), 'r')
    if file then
        installed = V.installed(file:read('*a'))
        file:close()
    end
end

-- Only once, when the window opens
function Update()
    Reload()
    if installed then
        SKIN:Bang('!EnableMeasure', 'measureLatest')
        SKIN:Bang('!UpdateMeasure', 'measureLatest')
    end
end

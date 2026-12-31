-- Finds the drives, assigns them to the places of the skin and shows their state, see Drives.inc.

local DETECT_EVERY = 10        -- updates between two searches for new drives
local BUSY_PERCENT, BUSY_RATE = 3, 3145728 -- a drive lights up from this activity in % or bytes per second
local READ, WRITE              -- colors of reading and writing, the ones of the graphs

local places = {}              -- place -> drive letter
local diskOf = {}              -- drive letter -> Windows disk number
local sensors = {}             -- Windows disk number -> sensor values
local light, colors = {}, {}   -- place -> brightness of the area (0 to 1) and its color
local counter = 0
local P                        -- parts that are visible, see SSDShow... in UserSettings.inc

local H, S, set, var, send     -- helpers, see Helpers.lua, Shared.lua and Send.lua

function Initialize()
    H = dofile(SKIN:GetVariable('@') .. 'Helpers.lua')(SKIN)
    S = dofile(SKIN:GetVariable('ROOTCONFIGPATH') .. 'SSDdash\\Shared.lua')(SKIN, H)
    set, var = H.set, H.var
    READ, WRITE = SKIN:GetVariable('GraphColor1'), SKIN:GetVariable('GraphColor2')
    send, Details = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'SSDdash\\Details')
    P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)
end

-- Drive letters from Variables.inc or, if none are set there, all fixed drives
local function findLetters()
    local letters = {}
    for letter in var('DriveLetters'):upper():gmatch('%a') do letters[#letters + 1] = letter end
    if #letters > 0 then return letters end

    local probe = SKIN:GetMeasure('measureDriveType')
    for code = string.byte('A'), string.byte('Z') do
        local letter = string.char(code)
        SKIN:Bang('!SetOption', 'measureDriveType', 'Drive', letter .. ':')
        SKIN:Bang('!UpdateMeasure', 'measureDriveType')
        if probe:GetStringValue() == 'Fixed' then letters[#letters + 1] = letter end
    end
    return letters
end

-- Hidden texts: height of a drive and positions of the other texts, relative to the previous meter (Letter, Percent, Label,
-- Temp, Free, State). An empty position is the one of the style in Circles.inc and Tiles.inc.
local function arrangement()
    local names, activity = P.shown('SSDShowNames'), P.shown('SSDShowActivity')
    local height, y = tonumber(var('DriveHeight')), { Percent = '', Label = '', Temp = '', Free = '', State = '' }
    if var('DriveLayout') == 'Circles' then
        if not names then height, y.Free = height - 28, '77r' end
        if not activity then height = height - 16 end
    elseif names and not activity then y.Percent = '8r'
    elseif activity and not names then y.Percent, y.Label, y.Temp, y.Free = '-8r', '0r', '17r', '-17r'
    elseif not names and P.shown('SSDShowTemps') then y.Percent, y.Label, y.Temp, y.Free = '-8r', '0r', '17r', '-9r'
    elseif not names then y.Percent, y.Label, y.Temp, y.Free = '0r', '0r', '0r', '0r' end
    return height, y
end

local function assign()
    local letters = findLetters()
    if #letters > S.places then print('Only the first ' .. S.places .. ' of ' .. #letters .. ' drives are shown') end

    local columns, changed = tonumber(var('Columns')), false
    local height, positions = arrangement()
    local row = tonumber(var('DriveRow')) - tonumber(var('DriveHeight')) + height
    for i = 1, S.places do
        local letter = letters[i]
        -- Also in the places without a drive, they would keep the skin large
        for text, position in pairs(positions) do set('Drive' .. i .. text, 'Y', position) end
        if places[i] ~= letter then
            changed = true
            places[i], light[i] = letter, 0
            S.connect(i, letter)
            if letter then set('Drive' .. i .. 'Letter', 'Text', letter .. ':') end
            -- Hidden drives stay in the corner, otherwise they would enlarge the window
            local x = letter and 20 + (i - 1) % columns * (tonumber(var('DriveWidth')) + tonumber(var('DriveGap'))) or 0
            local y = letter and 14 + math.floor((i - 1) / columns) * row or 0
            set('Drive' .. i, 'X', tostring(x))
            set('Drive' .. i, 'Y', tostring(y))
            SKIN:Bang(letter and '!ShowMeterGroup' or '!HideMeterGroup', 'Drive' .. i)
            for text, part in pairs({ Label = 'SSDShowNames', Temp = 'SSDShowTemps', State = 'SSDShowActivity' }) do
                if not P.shown(part) then SKIN:Bang('!HideMeter', 'Drive' .. i .. text) end
            end
        end
    end

    if changed then
        local count = math.max(1, math.min(#letters, S.places))
        local used = math.min(count, columns)
        local width = 40 + used * tonumber(var('DriveWidth')) + (used - 1) * tonumber(var('DriveGap'))
        SKIN:Bang('!SetVariable', 'BackgroundWidth', width)
        SKIN:Bang('!SetVariable', 'BackgroundHeight', 28 + math.ceil(count / columns) * row - (row - height))
        set('InfoButton', 'X', tostring(width - 20))
        set('InfoText', 'X', tostring(width - 11))
    end
end

-- Called by the settings window
function Toggle(part)
    P.toggle(part)
    places, counter = {}, 0
    Update()
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

-- "3 C: E:" -> C and E are on disk 3. A disk that is 100 % busy has no name at that moment, it keeps its number.
local function readDisks()
    for i = 1, S.places do
        local number, letters = SKIN:GetMeasure('measureDisk' .. i):GetStringValue():match('^(%d+)%s+(.+)$')
        if number then
            for letter in letters:gmatch('(%a):') do diskOf[letter] = number end
        end
    end
end

-- LibreHardwareMonitor: called when data.json was downloaded
function ReadSensors()
    sensors = {}
    H.hardware('^/', function(id, name, list, icon)
        if icon ~= 'hdd' then return end
        local values = {}
        for _, s in ipairs(list) do values[s.id] = s.value end
        local function value(sensor) return values[id .. sensor] end
        local spare, spareMin, written = value('/level/100'), value('/level/101'), value('/data/22')
        sensors[id:match('%d+$') or id] = {
            name = name, hdd = id:find('^/hdd/') ~= nil,
            temp = value('/temperature/0'), tempMax = value('/temperature/10'), life = value('/level/20'),
            spare = spare, warning = spare and spareMin and spare < spareMin,
            hours = value('/factor/24'), written = written and written / 1024   -- GB
        }
    end)
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    sensors = {}
end

-- Free space with fewer decimals than H.bytes(), so that it fits next to the circle
local function size(bytes)
    local gb = bytes / 1073741824
    if gb >= 1000 then return string.format('%.2f TB', gb / 1024) end
    return string.format(gb >= 100 and '%.0f GB' or '%.1f GB', gb)
end

local function show(i, letter)
    local meter = 'Drive' .. i
    local function value(kind) return H.value(meter .. kind) end
    local text, dark = var('textColor'), var('textColorDark')

    -- Activity: a busy drive lights up at once and fades out within a few updates
    local active, read, write = value('Active'), value('Read'), value('Write')
    local busy = active >= BUSY_PERCENT or read + write >= BUSY_RATE
    if read + write > 0 then colors[i] = read >= write and READ or WRITE end
    light[i] = math.max(busy and 0.4 + 0.6 * math.sqrt(active / 100) or 0, light[i] * 0.4)
    if light[i] < 0.1 then light[i] = 0 end
    local lit, color = light[i] > 0, colors[i] or READ
    set(meter, 'Shape', S.area('(#DriveWidth# - 1)', arrangement() - 1, color, light[i]))
    set(meter .. 'Activity', 'LineColor', color .. (busy and '' or active >= 0.2 and ',120' or ',1'))
    set(meter .. 'Label', 'FontColor', lit and text or dark)

    -- Space
    local used, free = value('Used'), value('Free')
    local total = used + free
    local percent = total > 0 and used / total * 100 or 0
    set(meter .. 'Free', 'Text', total > 0 and size(free) .. ' free' or '-')
    set(meter .. 'Percent', 'Text', string.format('%.0f%%', percent))
    local full = H.level(percent, var('DriveYellowStarts'), var('DriveRedStarts'), var('GreenColor'))
    set(meter .. 'Ring', 'LineColor', lit and full or S.dimmed(full))

    -- Temperature
    local sensor = sensors[diskOf[letter] or ''] or {}
    local yellow, red = S.limits(sensor)
    set(meter .. 'Temp', 'Text', sensor.temp and string.format('%.0f\176C', sensor.temp) or '')
    set(meter .. 'Temp', 'FontColor', H.level(sensor.temp, yellow, red, dark))

    -- What the drive does. A problem is shown instead while it is not busy.
    local state, stateColor = 'Idle', busy and color or dark
    if read + write > 0 then state = read >= write and 'Read ' .. H.rate(read) or 'Write ' .. H.rate(write)
    elseif active >= 0.5 then state = 'Active' end
    if sensor.warning and not busy then state, stateColor = 'Warning', var('YellowColor')
    elseif sensor.life and sensor.life <= S.lifeYellow and not busy then
        state, stateColor = string.format('Life %.0f%%', sensor.life), var(sensor.life <= S.lifeRed and 'RedColor' or 'YellowColor')
    end
    -- A problem is never hidden
    if not P.shown('SSDShowActivity') then
        local bad = stateColor == var('RedColor') or stateColor == var('YellowColor')
        if bad then set(meter .. 'Free', 'Text', state) end
        set(meter .. 'Free', 'FontColor', bad and stateColor or text)
    end
    set(meter .. 'State', 'Text', state)
    set(meter .. 'State', 'FontColor', stateColor)

    -- Details
    local tip = { letter .. ': ' .. H.measure(meter .. 'Used'):GetStringValue(), size(used) .. ' of ' .. size(total) .. ' used',
        'Read ' .. H.rate(read) .. ', write ' .. H.rate(write) .. string.format(', active %.0f%%', active) }
    if sensor.name then tip[#tip + 1] = sensor.name end
    if diskOf[letter] then tip[#tip + 1] = 'Windows disk ' .. diskOf[letter] end
    if sensor.temp then tip[#tip + 1] = string.format('%.0f\176C', sensor.temp) end
    if sensor.life then tip[#tip + 1] = string.format('Life %.0f%%', sensor.life) end
    if sensor.written then tip[#tip + 1] = string.format('%.1f TB written', sensor.written / 1000) end
    if sensor.hours then tip[#tip + 1] = string.format('%.0f hours in use (%.0f days)', sensor.hours, sensor.hours / 24) end
    if sensor.spare then tip[#tip + 1] = string.format('%.0f%% spare blocks', sensor.spare) end
    if sensor.tempMax then tip[#tip + 1] = string.format('Temperature limit %.0f\176C', sensor.tempMax) end
    set(meter, 'ToolTipText', table.concat(tip, '#CRLF#'))
end

function Open(i)
    if places[i] then SKIN:Bang('"' .. places[i] .. ':\\"') end
end

function Update()
    if counter % DETECT_EVERY == 0 then assign() end
    counter = counter + 1
    readDisks()
    for i = 1, S.places do
        if places[i] then show(i, places[i]) end
    end
    send({ places = places, disks = diskOf, sensors = sensors, light = light, colors = colors })
    return #places
end

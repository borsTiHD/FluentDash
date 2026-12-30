-- Finds the drives, assigns them to the places of the skin and shows their state, see Drives.inc.

local SLOTS = 12
local DETECT_EVERY = 10        -- updates between two searches for new drives
local LIFE_YELLOW, LIFE_RED = 20, 10
local BUSY_PERCENT, BUSY_RATE = 3, 3145728 -- a drive lights up from this activity in % or bytes per second
local READ, WRITE              -- colors of reading and writing, the ones of the graphs

local places = {}              -- place -> drive letter
local diskOf = {}              -- drive letter -> Windows disk number
local sensors = {}             -- Windows disk number (LibreHardwareMonitor) or drive letter (HWiNFO) -> sensor values
local shown = {}               -- last value of every option, so that only changes are sent
local light, colors = {}, {}   -- place -> brightness of the area (0 to 1) and its color
local counter = 0
local P                        -- parts that are visible, see SSDShow... in UserSettings.inc

-- Details window, see OnRefreshAction in Drives.inc
local send
local details = false
function Details(loaded) details = loaded end

function Initialize()
    READ, WRITE = SKIN:GetVariable('GraphColor1'), SKIN:GetVariable('GraphColor2')
    send = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'SSDdash\\Details')
    P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)
end

local function var(name) return SKIN:GetVariable(name, '') end

local function set(section, option, value)
    local key = section .. '|' .. option
    if shown[key] ~= value then
        shown[key] = value
        SKIN:Bang('!SetOption', section, option, value)
    end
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
    if #letters > SLOTS then print('Only the first ' .. SLOTS .. ' of ' .. #letters .. ' drives are shown') end

    local columns, changed = tonumber(var('Columns')), false
    local height, positions = arrangement()
    local row = tonumber(var('DriveRow')) - tonumber(var('DriveHeight')) + height
    for i = 1, SLOTS do
        local letter = letters[i]
        -- Also in the places without a drive, they would keep the skin large
        for text, position in pairs(positions) do set('Drive' .. i .. text, 'Y', position) end
        if places[i] ~= letter then
            changed = true
            places[i], light[i] = letter, 0
            local measure = 'measureDrive' .. i
            for _, kind in ipairs({ 'Used', 'Free', 'Idle', 'Read', 'Write', 'Active', 'Graph' }) do
                if letter then
                    SKIN:Bang('!SetOption', measure .. kind, (kind == 'Used' or kind == 'Free') and 'Drive' or 'Name', letter .. ':')
                    SKIN:Bang('!EnableMeasure', measure .. kind)
                    SKIN:Bang('!UpdateMeasure', measure .. kind)
                else
                    SKIN:Bang('!DisableMeasure', measure .. kind)
                end
            end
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
        local count = math.max(1, math.min(#letters, SLOTS))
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
    for i = 1, SLOTS do
        local number, letters = SKIN:GetMeasure('measureDisk' .. i):GetStringValue():match('^(%d+)%s+(.+)$')
        if number then
            for letter in letters:gmatch('(%a):') do diskOf[letter] = number end
        end
    end
end

-- LibreHardwareMonitor: called when data.json was downloaded
function ReadLHM()
    local data = SKIN:GetMeasure('measureLHMData'):GetStringValue()
    sensors = {}
    local position = 1
    while true do
        -- Only the parts about drives, they have this icon
        local _, start = data:find('images_icon/hdd.png', position, true)
        if not start then break end
        local stop = data:find('"HardwareId"', start, true) or #data
        position = stop
        local name, id = data:sub(math.max(1, start - 300), start):match('.*"Text":"([^"]*)".-"HardwareId":"([^"]+)"')
        local values = {}
        for text, sensor in data:sub(start, stop):gmatch('"Value":"([^"]*)","Max":"[^"]*","SensorId":"([^"]+)"') do
            values[sensor] = tonumber((text:gsub(',', '.'):match('^-?[%d.]+')))
        end
        local function value(sensor) return values[id .. sensor] end
        local spare, spareMin = value('/level/100'), value('/level/101')
        sensors[id:match('%d+$') or id] = {
            name = (name:gsub('%s+$', '')), hdd = id:find('^/hdd/') ~= nil,
            temp = value('/temperature/0'), tempMax = value('/temperature/10'), life = value('/level/20'),
            spare = spare, warning = spare and spareMin and spare < spareMin,
            hours = value('/factor/24'), written = value('/data/22')
        }
    end
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    sensors = {}
end

-- HWiNFO: the measures are bound to drive letters
local function readHWiNFO()
    sensors = {}
    local i = 1
    while SKIN:GetMeasure('measureHWiNFO' .. i .. 'Temp') do
        local function value(kind)
            local measure = SKIN:GetMeasure('measureHWiNFO' .. i .. kind)
            return measure and measure:GetValue()
        end
        local temp = value('Temp')
        if temp > 0 then            -- 0 = HWiNFO is not running
            local sensor = { temp = temp, life = value('Life'), warning = value('Warning') > 0, failure = value('Failure') > 0 }
            sensor.hdd = sensor.life == nil
            for letter in SKIN:GetMeasure('measureHWiNFO' .. i .. 'Temp'):GetOption('Letters'):upper():gmatch('%a') do sensors[letter] = sensor end
        end
        i = i + 1
    end
end

local function level(value, yellow, red, normal)
    if value >= red then return var('RedColor') elseif value >= yellow then return var('YellowColor') end
    return normal
end

local function size(bytes)
    local gb = bytes / 1073741824
    if gb >= 1000 then return string.format('%.2f TB', gb / 1024) end
    return string.format(gb >= 100 and '%.0f GB' or '%.1f GB', gb)
end

local function rate(bytes)
    local mb = bytes / 1048576
    if mb >= 1000 then return string.format('%.2f GB/s', mb / 1024) end
    if mb >= 1 then return string.format(mb >= 100 and '%.0f MB/s' or '%.1f MB/s', mb) end
    return string.format('%.0f KB/s', math.ceil(bytes / 1024))
end

-- The circle of an idle drive is a little darker
local function dimmed(color)
    return color .. (color:find(',') and ',150' or '96')
end

local function show(i, letter)
    local meter, measure = 'Drive' .. i, 'measureDrive' .. i
    local function value(kind) return SKIN:GetMeasure(measure .. kind):GetValue() end
    local text, dark = var('textColor'), var('textColorDark')

    -- Activity: a busy drive lights up at once and fades out within a few updates
    local active, read, write = value('Active'), value('Read'), value('Write')
    local busy = active >= BUSY_PERCENT or read + write >= BUSY_RATE
    if read + write > 0 then colors[i] = read >= write and READ or WRITE end
    light[i] = math.max(busy and 0.4 + 0.6 * math.sqrt(active / 100) or 0, light[i] * 0.4)
    if light[i] < 0.1 then light[i] = 0 end
    local lit, color = light[i] > 0, colors[i] or READ
    set(meter, 'Shape', string.format('Rectangle 0.5,0.5,(#DriveWidth# - 1),%d,6 | Fill Color %s,%.0f | StrokeWidth 1 | Stroke Color %s,%.0f',
        (arrangement()) - 1, color, lit and 70 * light[i] or 1, color, 220 * light[i]))
    set(meter .. 'Activity', 'LineColor', color .. (busy and '' or active >= 0.2 and ',120' or ',1'))
    set(meter .. 'Label', 'FontColor', lit and text or dark)

    -- Space
    local used, free = value('Used'), value('Free')
    local total = used + free
    local percent = total > 0 and used / total * 100 or 0
    set(meter .. 'Free', 'Text', total > 0 and size(free) .. ' free' or '-')
    set(meter .. 'Percent', 'Text', string.format('%.0f%%', percent))
    local full = level(percent, tonumber(var('DriveYellowStarts')), tonumber(var('DriveRedStarts')), var('GreenColor'))
    set(meter .. 'Ring', 'LineColor', lit and full or dimmed(full))

    -- Temperature
    local sensor = sensors[letter] or sensors[diskOf[letter] or ''] or {}
    local kind = sensor.hdd and 'HDD' or 'SSD'
    local red = sensor.tempMax or tonumber(var(kind .. 'TempRedStarts'))
    local yellow = sensor.tempMax and sensor.tempMax - 10 or tonumber(var(kind .. 'TempYellowStarts'))
    set(meter .. 'Temp', 'Text', sensor.temp and string.format('%.0f\176C', sensor.temp) or '')
    set(meter .. 'Temp', 'FontColor', level(sensor.temp or 0, yellow, red, dark))

    -- What the drive does. A problem is shown instead while it is not busy, a failure always.
    local state, stateColor = 'Idle', busy and color or dark
    if read + write > 0 then state = read >= write and 'Read ' .. rate(read) or 'Write ' .. rate(write)
    elseif active >= 0.5 then state = 'Active' end
    if sensor.failure then state, stateColor = 'Failure', var('RedColor')
    elseif sensor.warning and not busy then state, stateColor = 'Warning', var('YellowColor')
    elseif sensor.life and sensor.life <= LIFE_YELLOW and not busy then
        state, stateColor = string.format('Life %.0f%%', sensor.life), var(sensor.life <= LIFE_RED and 'RedColor' or 'YellowColor')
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
    local tip = { letter .. ': ' .. SKIN:GetMeasure(measure .. 'Used'):GetStringValue(), size(used) .. ' of ' .. size(total) .. ' used',
        'Read ' .. rate(read) .. ', write ' .. rate(write) .. string.format(', active %.0f%%', active) }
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
    if SKIN:GetMeasure('measureHWiNFO1Temp') then readHWiNFO() end
    for i = 1, SLOTS do
        if places[i] then show(i, places[i]) end
    end
    if details then send({ places = places, disks = diskOf, sensors = sensors, light = light, colors = colors }) end
    return #places
end

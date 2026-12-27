-- Finds the drives, assigns them to the places of the skin and shows their state, see Drives.inc.

local SLOTS = 12
local ROW_HEIGHT = 65
local DETECT_EVERY = 10        -- updates between two searches for new drives
local LIFE_YELLOW, LIFE_RED = 20, 10

local places = {}              -- place -> drive letter
local diskOf = {}              -- drive letter -> Windows disk number
local sensors = {}             -- Windows disk number (LibreHardwareMonitor) or drive letter (HWiNFO) -> sensor values
local shown = {}               -- last value of every option, so that only changes are sent
local counter = 0

-- Details window, see OnRefreshAction in Drives.inc
local send
local details = false
function Details(loaded) details = loaded end

function Initialize()
    send = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'SSDdash\\Details')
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

local function assign()
    local letters = findLetters()
    if #letters > SLOTS then print('Only the first ' .. SLOTS .. ' of ' .. #letters .. ' drives are shown') end

    local columns, changed = tonumber(var('Columns')), false
    for i = 1, SLOTS do
        local letter = letters[i]
        if places[i] ~= letter then
            changed = true
            places[i] = letter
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
            set('Drive' .. i, 'Y', tostring(letter and 20 + math.floor((i - 1) / columns) * ROW_HEIGHT or 0))
            SKIN:Bang(letter and '!ShowMeterGroup' or '!HideMeterGroup', 'Drive' .. i)
        end
    end

    if changed then
        local rows = math.max(1, math.ceil(math.min(#letters, SLOTS) / columns))
        set('Background', 'H', tostring(28 + rows * ROW_HEIGHT))
    end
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

local function show(i, letter)
    local meter, measure = 'Drive' .. i, 'measureDrive' .. i
    local function value(kind) return SKIN:GetMeasure(measure .. kind):GetValue() end
    local text, dark = var('textColor'), var('textColorDark')

    -- Space
    local used, free = value('Used'), value('Free')
    local total = used + free
    set(meter .. 'Free', 'Text', total > 0 and size(free) .. ' free' or '-')
    local percent = total > 0 and used / total * 100 or 0
    set(meter .. 'Percent', 'Text', string.format('%.0f%%', percent))
    set(meter .. 'Bar', 'BarColor', level(percent, tonumber(var('DriveYellowStarts')), tonumber(var('DriveRedStarts')), var('GreenColor')))

    -- Activity
    local active, read, write = value('Active'), value('Read'), value('Write')
    local busy = active >= 0.5 or read + write > 0
    set(meter .. 'Read', 'Text', 'R ' .. rate(read))
    set(meter .. 'Write', 'Text', 'W ' .. rate(write))
    set(meter .. 'State', 'Text', not busy and 'Idle' or active < 0.5 and 'Active <1%' or string.format('Active %.0f%%', active))
    set(meter .. 'State', 'FontColor', busy and text or dark)
    set(meter .. 'Dot', 'SolidColor', busy and '149,255,242' or var('barBGColor'))

    -- Temperature and life
    local sensor = sensors[letter] or sensors[diskOf[letter] or ''] or {}
    local kind = sensor.hdd and 'HDD' or 'SSD'
    local red = sensor.tempMax or tonumber(var(kind .. 'TempRedStarts'))
    local yellow = sensor.tempMax and sensor.tempMax - 10 or tonumber(var(kind .. 'TempYellowStarts'))
    set(meter .. 'Temp', 'Text', sensor.temp and string.format('%.0f\176C', sensor.temp) or '')
    set(meter .. 'Temp', 'FontColor', level(sensor.temp or 0, yellow, red, text))

    local life, color = '', text
    if sensor.failure then life, color = 'Failure', var('RedColor')
    elseif sensor.warning then life, color = 'Warning', var('YellowColor')
    elseif sensor.life then
        life = string.format('Life %.0f%%', sensor.life)
        color = level(-sensor.life, -LIFE_YELLOW, -LIFE_RED, text)
    elseif sensor.hdd then life, color = 'HDD', dark end
    set(meter .. 'Life', 'Text', life)
    set(meter .. 'Life', 'FontColor', color)

    -- Details
    local tip = { letter .. ': ' .. SKIN:GetMeasure(measure .. 'Used'):GetStringValue(), size(used) .. ' of ' .. size(total) .. ' used' }
    if sensor.name then tip[#tip + 1] = sensor.name end
    if diskOf[letter] then tip[#tip + 1] = 'Windows disk ' .. diskOf[letter] end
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
    if details then send({ places = places, disks = diskOf, sensors = sensors }) end
    return #places
end

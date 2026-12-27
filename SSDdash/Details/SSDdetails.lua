-- Values for the details window of SSDdash. Everything that is not special to the drives is in @Resources\Details\Details.lua.
-- Drives.lua of SSDdash finds the drives and reads their sensors, this script gets both through Receive().

local SLOTS = 12
local TOP, CARD, PROGRAMS = 60, 136, 122  -- first card, height of a card, height of the program list with the footer
local LIFE_YELLOW, LIFE_RED = 20, 10

local drives = {}              -- values of SSDdash
local places = {}              -- place -> drive letter, false = not set up yet
for i = 1, SLOTS do places[i] = false end
local set, value, var

-- Called by Drives.lua
function Receive(values)
    drives = values
end

local function assign()
    local count = 0
    for i = 1, SLOTS do
        local letter = drives.places and drives.places[i]
        if letter then count = i end
        if places[i] ~= letter then
            places[i] = letter
            for _, kind in ipairs({ 'Used', 'Free', 'Idle', 'Read', 'Write', 'Response', 'Active' }) do
                local measure = 'measureDrive' .. i .. kind
                if letter then
                    SKIN:Bang('!SetOption', measure, (kind == 'Used' or kind == 'Free') and 'Drive' or 'Name', letter .. ':')
                    SKIN:Bang('!EnableMeasure', measure)
                    SKIN:Bang('!UpdateMeasure', measure)
                else
                    SKIN:Bang('!DisableMeasure', measure)
                end
            end
            -- Hidden cards stay at the top, otherwise they would enlarge the window
            set('Card' .. i, 'Y', tostring(letter and TOP + math.floor((i - 1) / 2) * CARD or 0))
            SKIN:Bang(letter and '!ShowMeterGroup' or '!HideMeterGroup', 'Card' .. i)
        end
    end
    local bottom = TOP + math.ceil(count / 2) * CARD
    set('ProgramsHead', 'Y', tostring(bottom))
    set('Footer', 'Y', tostring(bottom + PROGRAMS - 24))
    D.setHeight(bottom + PROGRAMS)
end

local function sensorOf(letter)
    local sensors, disks = drives.sensors or {}, drives.disks or {}
    return sensors[letter] or sensors[disks[letter] or ''] or {}
end

local function showCard(i, letter)
    local card = 'Card' .. i
    local function get(kind) return value('Drive' .. i .. kind) end
    local text, dark = var('textColor'), var('textColorDark')
    local sensor, disk = sensorOf(letter), (drives.disks or {})[letter]

    set(card .. 'Name', 'Text', letter .. ': ' .. D.measure('Drive' .. i .. 'Used'):GetStringValue())

    -- Activity
    local active, read, write = get('Active'), get('Read'), get('Write')
    local busy = active >= 0.5 or read + write > 0
    set(card .. 'State', 'Text', not busy and 'Idle' or active < 0.5 and 'Active <1%' or string.format('Active %.0f%%', active))
    set(card .. 'State', 'FontColor', busy and text or dark)
    set(card .. 'Read', 'Text', 'Read ' .. D.rate(read))
    set(card .. 'Write', 'Text', 'Write ' .. D.rate(write))
    set(card .. 'Max', 'Text', D.highest('rate' .. letter, D.rate))

    -- Space
    local used, free = get('Used'), get('Free')
    local percent = used / math.max(used + free, 1) * 100
    set(card .. 'Space', 'Text', string.format('%s of %s used (%.0f%%)', D.bytes(used), D.bytes(used + free), percent))
    set(card .. 'Free', 'Text', D.bytes(free) .. ' free')
    set(card .. 'Bar', 'BarColor', D.level(percent, var('DriveYellowStarts'), var('DriveRedStarts'), var('GreenColor')))

    -- Temperature and life
    local kind = sensor.hdd and 'HDD' or 'SSD'
    local red = sensor.tempMax or tonumber(var(kind .. 'TempRedStarts'))
    local yellow = sensor.tempMax and sensor.tempMax - 10 or tonumber(var(kind .. 'TempYellowStarts'))
    set(card .. 'Temp', 'Text', D.format('%.0f\176C', sensor.temp))
    set(card .. 'Temp', 'FontColor', D.level(sensor.temp, yellow, red))
    set(card .. 'TempRange', 'Text', sensor.temp and D.rangeText('temp' .. letter, '%.0f') or '')

    local life, color = '', text
    if sensor.failure then life, color = 'Failure', var('RedColor')
    elseif sensor.warning then life, color = 'Warning', var('YellowColor')
    elseif sensor.life then
        life = string.format('Life %.0f%%', sensor.life)
        color = D.level(-sensor.life, -LIFE_YELLOW, -LIFE_RED)
    elseif sensor.hdd then life, color = 'HDD', dark end
    set(card .. 'Life', 'Text', life)
    set(card .. 'Life', 'FontColor', color)

    local usage = {}
    if sensor.written then usage[#usage + 1] = string.format('%.1f TB written', sensor.written / 1000) end
    if sensor.hours then usage[#usage + 1] = string.format('%.0f h', sensor.hours) end
    set(card .. 'Usage', 'Text', table.concat(usage, ' | '))

    set(card .. 'Model', 'Text', (sensor.name or '') .. (disk and (sensor.name and ', disk ' or 'Disk ') .. disk or ''))
    set(card .. 'Response', 'Text', get('Response') > 0 and string.format('%.1f ms per access', get('Response') * 1000) or '')
end

local function show()
    local used, free, count = 0, 0, 0
    for i = 1, SLOTS do
        if places[i] then
            count = count + 1
            used, free = used + value('Drive' .. i .. 'Used'), free + value('Drive' .. i .. 'Free')
            showCard(i, places[i])
        end
    end
    set('Title', 'Text', string.format('DRIVES: %d | %s of %s free', count, D.bytes(free), D.bytes(used + free)))
    D.programs('Top', 8, D.rate)
end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    set, value, var, D.show = D.set, D.value, D.var, show
end

function Update()
    assign()
    for i = 1, SLOTS do
        local letter = places[i]
        if letter then
            D.track('rate' .. letter, value('Drive' .. i .. 'Read') + value('Drive' .. i .. 'Write'))
            D.track('temp' .. letter, sensorOf(letter).temp)
        end
    end
    return D.update()
end

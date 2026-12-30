-- Values for the details window of SSDdash. Everything that is not special to the drives is in @Resources\Details\Details.lua.
-- Drives.lua of SSDdash finds the drives and reads their sensors, this script gets both through Receive().

local SLOTS = 12
local TOP, CARD, PROGRAMS = 54, 146, 122  -- first card, height of a card, height of the program list with the footer
local WIDTH, HEIGHT = 360, 138  -- size of a card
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
            for _, kind in ipairs({ 'Used', 'Free', 'Idle', 'Read', 'Write', 'Response', 'Active', 'Graph' }) do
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
    local bottom = TOP + math.ceil(count / 2) * CARD + 8
    set('ProgramsHead', 'Y', tostring(bottom))
    set('Footer', 'Y', tostring(bottom + PROGRAMS - 24))
    D.setHeight(bottom + PROGRAMS)
end

local function sensorOf(letter)
    local sensors, disks = drives.sensors or {}, drives.disks or {}
    return sensors[letter] or sensors[disks[letter] or ''] or {}
end

-- "253.5 of 301.6 GB", the unit only once if it is the same
local function spaceNote(used, total)
    local usedText, totalText = D.bytes(used), D.bytes(total)
    local number, unit = usedText:match('^(%S+) (%S+)$')
    return (unit and totalText:find(unit, 1, true) and number or usedText) .. ' of ' .. totalText
end

-- The circle of an idle drive is a little darker
local function dimmed(color)
    return color .. (color:find(',') and ',150' or '96')
end

local function showCard(i, letter)
    local card = 'Card' .. i
    local function get(kind) return value('Drive' .. i .. kind) end
    local text, dark = var('textColor'), var('textColorDark')
    local sensor, disk = sensorOf(letter), (drives.disks or {})[letter]

    set(card .. 'Letter', 'Text', letter .. ':')
    set(card .. 'Name', 'Text', D.measure('Drive' .. i .. 'Used'):GetStringValue())
    set(card .. 'Model', 'Text', (sensor.name or '') .. (disk and (sensor.name and ', disk ' or 'Disk ') .. disk or ''))

    -- Activity: SSDdash decides how bright the card of a busy drive is and in which color
    local light, color = (drives.light or {})[i] or 0, (drives.colors or {})[i] or var('GraphColor1')
    local active, read, write = get('Active'), get('Read'), get('Write')
    local lit, working = light > 0, active >= 0.5 or read + write > 0
    set(card, 'Shape', string.format('Rectangle 0.5,0.5,%d,%d,6 | Fill Color %s,%.0f | StrokeWidth 1 | Stroke Color %s,%.0f',
        WIDTH - 1, HEIGHT - 1, color, lit and 70 * light or 1, color, 220 * light))
    set(card .. 'Activity', 'LineColor', color .. (lit and '' or active >= 0.2 and ',120' or ',1'))
    set(card .. 'Name', 'FontColor', text)
    set(card .. 'State', 'Text', not working and 'Idle' or active < 0.5 and 'Active <1%' or string.format('Active %.0f%%', active))
    set(card .. 'State', 'FontColor', lit and color or working and text or dark)
    set(card .. 'Read', 'Text', 'Read ' .. D.rate(read))
    set(card .. 'Write', 'Text', 'Write ' .. D.rate(write))
    set(card .. 'Max', 'Text', D.highest('rate' .. letter, D.rate))

    -- Space
    local used, free = get('Used'), get('Free')
    local percent = used / math.max(used + free, 1) * 100
    local full = D.level(percent, var('DriveYellowStarts'), var('DriveRedStarts'), var('GreenColor'))
    set(card .. 'Percent', 'Text', string.format('%.0f%%', percent))
    set(card .. 'Ring', 'LineColor', lit and full or dimmed(full))
    set(card .. 'Space', 'Text', D.bytes(free) .. ' free')
    set(card .. 'SpaceNote', 'Text', spaceNote(used, used + free))

    -- Temperature
    local kind = sensor.hdd and 'HDD' or 'SSD'
    local red = sensor.tempMax or tonumber(var(kind .. 'TempRedStarts'))
    local yellow = sensor.tempMax and sensor.tempMax - 10 or tonumber(var(kind .. 'TempYellowStarts'))
    set(card .. 'Temp', 'Text', D.format('%.0f\176C', sensor.temp))
    set(card .. 'Temp', 'FontColor', D.level(sensor.temp, yellow, red))
    set(card .. 'TempNote', 'Text', sensor.temp and D.rangeText('temp' .. letter, '%.0f') or '')

    -- Life
    local life, lifeColor = '-', text
    if sensor.failure then life, lifeColor = 'Failure', var('RedColor')
    elseif sensor.warning then life, lifeColor = 'Warning', var('YellowColor')
    elseif sensor.life then
        life = string.format('%.0f%%', sensor.life)
        lifeColor = D.level(-sensor.life, -LIFE_YELLOW, -LIFE_RED)
    elseif sensor.hdd then life, lifeColor = 'HDD', dark end
    set(card .. 'Life', 'Text', life)
    set(card .. 'Life', 'FontColor', lifeColor)

    set(card .. 'Written', 'Text', D.format('%.1f TB', sensor.written and sensor.written / 1000))
    set(card .. 'Usage', 'Text', D.format('%.0f h', sensor.hours))
    set(card .. 'UsageNote', 'Text', sensor.hours and string.format('%.0f days', sensor.hours / 24) or '')
    set(card .. 'Response', 'Text', get('Response') > 0 and string.format('%.1f ms', get('Response') * 1000) or '-')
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

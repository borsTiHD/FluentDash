-- Starts Battery.ps1 every BatteryCheckRate updates and shows one ring per device.

local PLACES = 8               -- places for devices in BATTERYdash.ini
local ROW = 4                  -- places in a row
local WIDTH, HEIGHT = 80, 100  -- size of a place
local NAME = 12                -- letters that fit below a ring
local TIMEOUT = 25             -- seconds until a check without an answer counts as failed

-- Signs of the font Segoe MDL2 Assets
local ICONS = { HEADSET = 'E95B', KEYBOARD = 'E92E', MOUSE = 'E962', CONTROLLER = 'E7FC', SPEAKER = 'E7F5' }
local OTHER, BOLT = 'E83F', 'E945'

-- Steps of the Xbox controller
local STEPS = { E = { 5, 'Empty' }, L = { 33, 'Low' }, M = { 66, 'Medium' }, F = { 100, 'Full' } }

-- { source, key, kind, name, percent = nil if unknown, text, state, hours }
local devices = {}
local shown = {}
local message = ''             -- shown without devices
local updates, started = 0, nil
local rate, yellow, red

-- Only sends changes
local function set(section, option, value)
    local key = section .. '|' .. option
    if shown[key] ~= value then
        shown[key] = value
        SKIN:Bang('!SetOption', section, option, value)
    end
end

local function var(name) return SKIN:GetVariable(name, '') end
local function number(name, default) return tonumber(var(name)) or default end

function Initialize()
    rate = math.max(5, number('BatteryCheckRate', 30))
    yellow, red = number('BatteryYellowStarts', 30), number('BatteryRedStarts', 15)
end

-- Also called by the context menu
function Check()
    if started and os.time() - started < TIMEOUT then return end
    started, updates = os.time(), 0
    SKIN:Bang('!CommandMeasure', 'measureDevices', 'Run')
end

function Update()
    if updates % rate == 0 then Check() end
    updates = updates + 1
    return #devices
end

---------------------------------------------------------------- Skin

-- "G303 SHROUD EDITION" -> "G303 SHROUD", the tooltip has the full name
local function short(name)
    while #name > NAME and name:find(' ') do name = name:gsub('%s+%S*$', '') end
    return name
end

local function tooltip(d)
    local lines = { d.name, d.text }
    if d.state == 'off' then lines[2] = d.percent and 'Switched off or asleep, last value: ' .. d.text or 'Switched off or asleep'
    elseif d.state == 'charging' then lines[2] = d.text .. ', charging'
    elseif d.state == 'full' then lines[2] = d.text .. ', fully charged' end
    if d.hours and d.state == '' then lines[3] = 'About ' .. d.hours .. ' hours left' end
    return table.concat(lines, '#CRLF#')
end

-- x, y = center of the ring
local function place(name, x, y)
    for meter, offset in pairs({ Area = { -38, -30 }, RingBack = { 0, 0 }, Ring = { 0, 0 }, Bolt = { 0, 14 }, Value = { 0, 40 }, Name = { 0, 55 } }) do
        set(name .. meter, 'X', string.format('%.0f', x + offset[1]))
        set(name .. meter, 'Y', string.format('%.0f', y + offset[2]))
    end
    set(name .. 'Icon', 'X', string.format('%.0f', x))
end

local function show()
    local count = math.min(#devices, PLACES)
    for i = 1, PLACES do
        local d, name = devices[i], 'Place' .. i
        if i <= count then
            local row = math.floor((i - 1) / ROW)
            local x, y = 20 + WIDTH * ((i - 1) % ROW + 0.5), 85 + row * HEIGHT
            local off, plugged = d.state == 'off', d.state == 'charging' or d.state == 'full'
            place(name, x, y)

            local color = 'GreenColor'
            if off then color = 'textColorDark'
            elseif not plugged and d.percent and d.percent <= red then color = 'RedColor'
            elseif not plugged and d.percent and d.percent <= yellow then color = 'YellowColor' end
            set('measure' .. name, 'Formula', tostring(d.percent or 0))
            set(name .. 'Ring', 'LineColor', (d.percent or 0) > 0 and var(color) or '0,0,0,1')

            set(name .. 'Icon', 'Text', '[\\x' .. (ICONS[d.kind] or OTHER) .. ']')
            set(name .. 'Icon', 'Y', string.format('%.0f', plugged and y - 4 or y))
            set(name .. 'Icon', 'FontColor', var(off and 'textColorDark' or 'textColor'))
            set(name .. 'Bolt', 'Text', plugged and '[\\x' .. BOLT .. ']' or '')
            set(name .. 'Value', 'Text', d.text)
            set(name .. 'Value', 'FontColor', var(off and 'textColorDark' or 'textColor'))
            set(name .. 'Name', 'Text', short(d.name))
            set(name .. 'Area', 'ToolTipText', tooltip(d))
        else
            -- Hidden meters would keep the skin large
            place(name, 60, 85)
            set(name .. 'Icon', 'Y', '85')
        end
        SKIN:Bang(i <= count and '!ShowMeterGroup' or '!HideMeterGroup', name)
    end
    -- The width follows the number of devices. The hidden message would keep the skin wide, so it is moved and empty then.
    set('Message', 'Text', count == 0 and message or '')
    set('Message', 'X', count == 0 and '180' or '60')
    SKIN:Bang('!SetVariable', 'BackgroundWidth', string.format('%.0f', 40 + WIDTH * (count == 0 and ROW or math.min(count, ROW))))
    SKIN:Bang('!SetVariable', 'BackgroundHeight', string.format('%.0f', 160 + HEIGHT * math.max(0, math.ceil(count / ROW) - 1)))
    SKIN:Bang('!UpdateMeasureGroup', 'Places')
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

---------------------------------------------------------------- Devices

-- Battery.ps1 has finished
function Read()
    started = nil
    local found, last, counts, logitech = {}, {}, {}, nil
    for _, d in ipairs(devices) do last[d.key] = d end

    for line in SKIN:GetMeasure('measureDevices'):GetStringValue():gmatch('[^\r\n]+') do
        local source, kind, name, percent, state, hours = line:match('^(%a+);([%w_]+);([^;]*);([^;]*);(%a*);(%d*)$')
        if source then
            -- Two devices with the same name
            local key = source .. kind .. name
            counts[key] = (counts[key] or 0) + 1
            key = key .. counts[key]
            local step = STEPS[percent]
            local d = { source = source, key = key, kind = kind, name = name, state = state, hours = tonumber(hours) }
            d.percent = step and step[1] or tonumber(percent)
            if not d.percent and last[key] then d.percent, d.text = last[key].percent, last[key].text
            else d.text = step and step[2] or d.percent and d.percent .. '%' or '-' end
            found[#found + 1] = d
        else
            logitech = line:match('^ghub;(%a+)$') or logitech
        end
    end

    -- G HUB does not answer: keep its devices with their last values
    if logitech ~= 'ok' then
        local kept = {}
        for _, d in ipairs(devices) do
            if d.source == 'ghub' then
                d.state = 'off'
                kept[#kept + 1] = d
            end
        end
        for _, d in ipairs(found) do if d.source ~= 'ghub' then kept[#kept + 1] = d end end
        found = kept
    end
    devices = found
    message = logitech == 'ok' and 'No wireless devices found' or 'No devices found, G HUB is not running'
    show()
end

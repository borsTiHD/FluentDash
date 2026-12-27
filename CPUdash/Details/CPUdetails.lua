-- Collects the sensor values for the details window of CPUdash, remembers the lowest and highest ones
-- and shows or hides the window. Texts are only written while the window is visible.

local CORES = 8
local SKIP = 3                 -- the first load values are not valid yet

local now = { P = {}, E = {} } -- current sensor values
local range = {}               -- name -> lowest and highest value with time
local shown = {}               -- last value of every option, so that only changes are sent
local visible, updates = false, 0
local since = os.date('%H:%M')

local WIDTH, HEIGHT = 660, 584 -- size of the window at zoom 1
local zoom, wanted, saved      -- shown zoom, zoom after the last step of the wheel, zoom in Variables.inc
local steps = 0                -- steps of the wheel that are not applied yet

local function var(name) return SKIN:GetVariable(name, '') end
local function measure(name) return SKIN:GetMeasure('measure' .. name) end

local function set(section, option, value)
    local key = section .. '|' .. option
    if shown[key] ~= value then
        shown[key] = value
        SKIN:Bang('!SetOption', section, option, value)
    end
end

local function track(name, value)
    if not value then return end
    local r = range[name]
    if not r then
        r = { min = value, max = value, minTime = os.time(), maxTime = os.time() }
        range[name] = r
    end
    if value < r.min then r.min, r.minTime = value, os.time() end
    if value > r.max then r.max, r.maxTime = value, os.time() end
end

local function highest(cores, key)
    local result
    for i = 1, CORES do
        local value = cores[i] and cores[i][key]
        if value and (not result or value > result) then result = value end
    end
    return result
end

-- LibreHardwareMonitor: called when data.json was downloaded
function ReadLHM()
    local data = SKIN:GetMeasure('measureLHMData'):GetStringValue()
    local new = { P = {}, E = {} }
    for i = 1, CORES do new.P[i], new.E[i] = {}, {} end

    local function read(first, last, use)
        for name, text, id in data:sub(first, last):gmatch('"Text":"([^"]*)","Min":"[^"]*","Value":"([^"]*)","Max":"[^"]*","SensorId":"([^"]+)"') do
            local value = tonumber((text:gsub(',', '.'):match('^-?[%d.]+')))
            if value then use(name, value, id) end
        end
    end

    local first = data:find('"HardwareId":"/%a*cpu/')
    if first then
        read(first, data:find('"HardwareId"', first + 12, true) or #data, function(name, value, id)
            local kind = id:match('/(%a+)/%d+$')
            local core, number, rest = name:match('^([PE])%-Core #(%d+)(.*)$')
            local target = core and new[core][tonumber(number)]
            if target and rest == '' and (kind == 'clock' or kind == 'temperature') then target[kind] = value
            elseif target and rest:find('TjMax') then new.margin = math.min(new.margin or value, value)
            elseif kind == 'power' and name == 'CPU Package' then new.power = value
            elseif kind == 'power' and name == 'CPU Cores' then new.coresPower = value
            elseif kind == 'voltage' and name == 'CPU Core' then new.voltage = value end
        end)
    end
    for key, id in pairs({ pump = var('LHM-MOBO-PUMP-Fan'), fan = var('LHM-MOBO-SYS1-Fan') }) do
        local at = data:find('"SensorId":"' .. id .. '"', 1, true)
        if at then read(math.max(1, at - 300), at + #id + 13, function(_, value, found) if found == id then new[key] = value end end) end
    end
    now = new
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    now = { P = {}, E = {} }
end

-- HWiNFO: only the sensors that are set in Variables.inc, 0 = not available
local function readHWiNFO()
    local function value(name)
        local v = measure(name) and measure(name):GetValue() or 0
        return v > 0 and v or nil
    end
    now = { P = {}, E = {}, power = value('CPUPowerUsage'), voltage = value('CPUVoltage'), pump = value('PUMPfan'), fan = value('SYS1fan') }
    for i = 1, CORES do now.P[i] = { clock = value('CPU' .. i - 1 .. 'speed'), temperature = value('CPU' .. i - 1 .. 'Temp') } end
end

local function level(value, yellow, red, normal)
    if value and value >= tonumber(var(red)) then return var('RedColor') elseif value and value >= tonumber(var(yellow)) then return var('YellowColor') end
    return normal
end

local function format(pattern, value) return value and string.format(pattern, value) or '-' end

-- "36 - 91" with an optional factor, "at" adds the time of the highest value
local function rangeText(name, pattern, at)
    local r = range[name]
    if not r then return '' end
    return string.format(pattern .. ' - ' .. pattern, r.min, r.max) .. (at and os.date(' (%H:%M)', r.maxTime) or '')
end

local function show()
    local text = var('textColor')
    local pTemp, eTemp = highest(now.P, 'temperature'), highest(now.E, 'temperature')
    local pClock, eClock = highest(now.P, 'clock'), highest(now.E, 'clock')

    set('LoadValue', 'Text', format('%.0f%%', measure('CPUavg'):GetValue()))
    set('LoadValue2', 'Text', format('%.0f%%', measure('CPUbusiest'):GetValue()))
    set('LoadMinMax', 'Text', range.load and string.format('max %.0f%%', range.load.max) .. os.date(' (%H:%M)', range.load.maxTime) or '')
    set('TempValue', 'Text', format('%.0f\176C', pTemp))
    set('TempValue', 'FontColor', level(pTemp, 'CPUTempYellowStarts', 'CPUTempRedStarts', text))
    set('TempValue2', 'Text', format('%.0f\176C', eTemp))
    set('TempMinMax', 'Text', rangeText('temp', '%.0f', true))
    set('ClockValue', 'Text', format('%.2f', pClock and pClock / 1000))
    set('ClockValue2', 'Text', format('%.2f GHz', eClock and eClock / 1000))
    set('ClockMinMax', 'Text', rangeText('clock', '%.2f'))
    set('PowerValue', 'Text', format('%.0f W', now.power))
    set('PowerMinMax', 'Text', rangeText('power', '%.0f', true))

    for i = 1, CORES do
        for _, k in ipairs({ 'P', 'E' }) do
            local core, name = now[k][i] or {}, k .. i
            local max = range[name] and range[name].max
            set(name .. 'Clock', 'Text', format('%.2f', core.clock and core.clock / 1000))
            set(name .. 'Temp', 'Text', format('%.0f\176C', core.temperature))
            set(name .. 'Temp', 'FontColor', level(core.temperature, 'CPUTempYellowStarts', 'CPUTempRedStarts', text))
            set(name .. 'Max', 'Text', format('%.0f\176C', max))
            set(name .. 'Max', 'FontColor', level(max, 'CPUTempYellowStarts', 'CPUTempRedStarts', var('textColorDark')))
        end
        for bar, source in pairs({ ['P' .. i .. 'Bar1'] = 'CPU' .. i .. 'T1', ['P' .. i .. 'Bar2'] = 'CPU' .. i .. 'T2', ['E' .. i .. 'Bar1'] = 'ECPU' .. i }) do
            set(bar, 'BarColor', level(measure(source):GetValue(), 'YellowStarts', 'RedStarts', var('GreenColor')))
        end
        set('Top' .. i .. 'Pct', 'Text', string.format('%.1f%%', measure('Top' .. i):GetValue()))
    end

    for name, item in pairs({
        Voltage = { now.voltage, '%.2f V', '%.2f' }, CoresPower = { now.coresPower, '%.0f W', '%.0f' }, Margin = { now.margin, '%.0f\176C', '%.0f' },
        Pump = { now.pump, '%.0f rpm', '%.0f' }, Fan = { now.fan, '%.0f rpm', '%.0f' },
        Processes = { measure('Processes'):GetValue(), '%.0f', '%.0f' }, Threads = { measure('Threads'):GetValue(), '%.0f', '%.0f' }
    }) do
        set(name .. 'Now', 'Text', format(item[2], item[1]))
        set(name .. 'Range', 'Text', rangeText(name, item[3]))
    end
    set('UptimeNow', 'Text', measure('Uptime'):GetStringValue())
    set('Footer', 'Text', string.format('Graphs: last %.0f minutes. Lowest and highest values since %s. Click to close, mouse wheel to zoom (%.0f%%).',
        300 * tonumber(var('SkinUpdate')) / 60000, since, zoom * 100))
end

function Open()
    visible = true
    show()
    SKIN:Bang('!UpdateMeterGroup', 'Text')
    SKIN:Bang('!Redraw')
    SKIN:Bang('!ShowFade')
end

function Close()
    if visible then
        visible = false
        SKIN:Bang('!HideFade')
        if zoom ~= saved then
            saved = zoom
            SKIN:Bang('!WriteKeyValue', 'Variables', 'DetailsZoom', tostring(zoom), var('ROOTCONFIGPATH') .. 'Variables.inc')
        end
    end
end

-- One step of the mouse wheel. The window never gets higher than the screen.
function Zoom(step)
    steps = steps + 1
    local largest = math.max(1, math.floor(tonumber(var('WORKAREAHEIGHT')) / HEIGHT * 10) / 10)
    wanted = math.max(1, math.min(largest, math.floor(wanted * 10 + 0.5 + step) / 10))
end

-- Changes the size without a refresh, so that graphs and highest values are kept. Waits for the last step of the
-- wheel, because every change adds one point to the graphs.
function ApplyZoom()
    steps = steps - 1
    if steps > 0 or wanted == zoom then return end
    zoom = wanted
    SKIN:Bang('!SetOption', 'Background', 'Shape', string.format('Rectangle 0,0,%d,%d | Fill Color 0,0,0,1 | StrokeWidth 0', WIDTH * zoom, HEIGHT * zoom))
    SKIN:Bang('!SetOptionGroup', 'Zoom', 'TransformationMatrix', string.format('%.1f;0;0;%.1f;0;0', zoom, zoom))
    show()
    SKIN:Bang('!UpdateMeter', 'Background')
    SKIN:Bang('!UpdateMeterGroup', 'Zoom')
    SKIN:Bang('!ShowMeter', 'Background')     -- makes Rainmeter check the window size
    SKIN:Bang('!Redraw')
end

function Toggle()
    if visible then Close() else Open() end
end

function Initialize()
    zoom = tonumber(var('DetailsZoom')) or 1
    wanted, saved = zoom, zoom
end

function Update()
    updates = updates + 1
    if not SKIN:GetMeasure('measureLHMData') then readHWiNFO() end
    local pClock, eClock = highest(now.P, 'clock'), highest(now.E, 'clock')

    -- Graphs
    for name, value in pairs({ PTemp = highest(now.P, 'temperature') or 0, ETemp = highest(now.E, 'temperature') or 0,
                               PClock = pClock or 0, EClock = eClock or 0, Power = now.power or 0 }) do
        set('measure' .. name, 'Formula', tostring(value))
    end

    -- Lowest and highest values
    if updates > SKIP then
        track('load', measure('CPUavg'):GetValue())
        track('Processes', measure('Processes'):GetValue())
        track('Threads', measure('Threads'):GetValue())
    end
    track('temp', highest(now.P, 'temperature'))
    track('clock', pClock and pClock / 1000)
    track('power', now.power)
    track('Voltage', now.voltage)
    track('CoresPower', now.coresPower)
    track('Margin', now.margin)
    track('Pump', now.pump)
    track('Fan', now.fan)
    for i = 1, CORES do
        track('P' .. i, now.P[i] and now.P[i].temperature)
        track('E' .. i, now.E[i] and now.E[i].temperature)
    end

    if visible then show() end
    return visible and 1 or 0
end

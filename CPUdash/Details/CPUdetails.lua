-- Values for the details window of CPUdash. Everything that is not special to the CPU is in @Resources\Details\Details.lua.

local CORES = 8
local now = { P = {}, E = {} } -- current sensor values
local set, value, var

local function highest(cores, key)
    local result
    for i = 1, CORES do
        local v = cores[i] and cores[i][key]
        if v and (not result or v > result) then result = v end
    end
    return result
end

-- LibreHardwareMonitor: called when data.json was downloaded
function ReadSensors()
    local new = { P = {}, E = {} }
    for i = 1, CORES do new.P[i], new.E[i] = {}, {} end

    D.hardware('^/%a*cpu/0$', function(_, _, sensors)
        for _, s in ipairs(sensors) do
            local kind = s.id:match('/(%a+)/%d+$')
            local core, number, rest = s.name:match('^([PE])%-Core #(%d+)(.*)$')
            local target = core and new[core][tonumber(number)]
            if target and rest == '' and (kind == 'clock' or kind == 'temperature') then target[kind] = s.value
            elseif target and rest:find('TjMax') then new.margin = math.min(new.margin or s.value, s.value)
            elseif kind == 'power' and s.name == 'CPU Package' then new.power = s.value
            elseif kind == 'power' and s.name == 'CPU Cores' then new.coresPower = s.value
            elseif kind == 'voltage' and s.name == 'CPU Core' then new.voltage = s.value end
        end
    end)
    D.hardware('^/lpc/', function(_, _, sensors)
        for _, s in ipairs(sensors) do
            if s.id == var('LHM-MOBO-PUMP-Fan') then new.pump = s.value elseif s.id == var('LHM-MOBO-SYS1-Fan') then new.fan = s.value end
        end
    end)
    now = new
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    now = { P = {}, E = {} }
end

-- HWiNFO: only the sensors that are set in Variables.inc, 0 = not available
local function readHWiNFO()
    local function get(name)
        local v = D.measure(name) and value(name) or 0
        return v > 0 and v or nil
    end
    now = { P = {}, E = {}, power = get('CPUPowerUsage'), voltage = get('CPUVoltage'), pump = get('PUMPfan'), fan = get('SYS1fan') }
    for i = 1, CORES do now.P[i] = { clock = get('CPU' .. i - 1 .. 'speed'), temperature = get('CPU' .. i - 1 .. 'Temp') } end
end

local function temperatureColor(v, normal)
    return D.level(v, var('CPUTempYellowStarts'), var('CPUTempRedStarts'), normal)
end

local function show()
    local pTemp, eTemp = highest(now.P, 'temperature'), highest(now.E, 'temperature')
    local pClock, eClock = highest(now.P, 'clock'), highest(now.E, 'clock')

    set('LoadValue', 'Text', D.format('%.0f%%', value('CPUavg')))
    set('LoadValue2', 'Text', D.format('%.0f%%', value('CPUbusiest')))
    set('LoadRange', 'Text', D.highest('load', '%.0f%%'))
    set('TempValue', 'Text', D.format('%.0f\176C', pTemp))
    set('TempValue', 'FontColor', temperatureColor(pTemp))
    set('TempValue2', 'Text', D.format('%.0f\176C', eTemp))
    set('TempRange', 'Text', D.rangeText('temp', '%.0f', true))
    set('ClockValue', 'Text', D.format('%.2f', pClock and pClock / 1000))
    set('ClockValue2', 'Text', D.format('%.2f GHz', eClock and eClock / 1000))
    set('ClockRange', 'Text', D.rangeText('clock', '%.2f'))
    set('PowerValue', 'Text', D.format('%.0f W', now.power))
    set('PowerRange', 'Text', D.rangeText('power', '%.0f', true))

    for i = 1, CORES do
        for _, k in ipairs({ 'P', 'E' }) do
            local core, name = now[k][i] or {}, k .. i
            set(name .. 'Clock', 'Text', D.format('%.2f', core.clock and core.clock / 1000))
            set(name .. 'Temp', 'Text', D.format('%.0f\176C', core.temperature))
            set(name .. 'Temp', 'FontColor', temperatureColor(core.temperature))
            set(name .. 'Max', 'Text', D.format('%.0f\176C', D.max(name)))
            set(name .. 'Max', 'FontColor', temperatureColor(D.max(name), var('textColorDark')))
        end
        for bar, source in pairs({ ['P' .. i .. 'Bar1'] = 'CPU' .. i .. 'T1', ['P' .. i .. 'Bar2'] = 'CPU' .. i .. 'T2', ['E' .. i .. 'Bar1'] = 'ECPU' .. i }) do
            set(bar, 'BarColor', D.level(value(source), var('YellowStarts'), var('RedStarts'), var('GreenColor')))
        end
    end
    D.programs('Top', 8, '%.1f%%')
    set('UptimeNow', 'Text', D.measure('Uptime'):GetStringValue())
end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    set, value, var, D.show = D.set, D.value, D.var, show
    D.rows({
        { 'Voltage', function() return now.voltage end, '%.2f V', '%.2f' },
        { 'CoresPower', function() return now.coresPower end, '%.0f W', '%.0f' },
        { 'Margin', function() return now.margin end, '%.0f\176C', '%.0f' },
        { 'Pump', function() return now.pump and now.pump * tonumber(var('PumpRpmFactor')) end, '%.0f rpm', '%.0f' },
        { 'Fan', function() return now.fan end, '%.0f rpm', '%.0f' },
        { 'Processes', function() return value('Processes') end, '%.0f', '%.0f' },
        { 'Threads', function() return value('Threads') end, '%.0f', '%.0f' }
    })
end

function Update()
    if not D.lhm then readHWiNFO() end
    local pTemp, pClock = highest(now.P, 'temperature'), highest(now.P, 'clock')
    D.graph('PTemp', pTemp)
    D.graph('ETemp', highest(now.E, 'temperature'))
    D.graph('PClock', pClock)
    D.graph('EClock', highest(now.E, 'clock'))
    D.graph('Power', now.power)

    D.track('load', value('CPUavg'))
    D.track('temp', pTemp)
    D.track('clock', pClock and pClock / 1000)
    D.track('power', now.power)
    for i = 1, CORES do
        D.track('P' .. i, now.P[i] and now.P[i].temperature)
        D.track('E' .. i, now.E[i] and now.E[i].temperature)
    end
    return D.update()
end

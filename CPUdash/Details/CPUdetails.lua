-- Values for the details window of CPUdash. Everything that is not special to the CPU is in @Resources\Details\Details.lua,
-- the cores and sensors are in CPUdash\Cores.lua.

local TOP, ROW = 253, 17       -- first row of cores, distance between two rows
local LEFT, RIGHT = 20, 340    -- the two tables
local BOTTOM = 190             -- height of everything below the cores
local C, set, value, var     -- D is global, the skin calls its functions
local below                    -- distance of the meters below the cores to the last row

-- P-cores on the left, E-cores on the right. A CPU with only one kind of cores is split into two halves.
local function layout()
    local hybrid, count = C.slow > 0, #C.list
    local left = hybrid and C.fast or math.ceil(count / 2)
    local rows = math.max(left, count - left)

    for i = 1, C.places do
        local core, name = C.list[i], 'Core' .. i
        if core then
            local x = i <= left and LEFT or RIGHT
            local y = TOP + (i <= left and i - 1 or i - left - 1) * ROW
            local double = #core.threads > 1
            for part, offset in pairs({ Name = 0, Bar1 = 24, Bar2 = 24, Load = 164, Clock = 212, Temp = 252, Max = 300 }) do
                set(name .. part, 'X', x + offset)
                set(name .. part, 'Y', part == 'Bar1' and y - 5 or part == 'Bar2' and y + 1 or y)
            end
            set(name .. 'Name', 'Text', core.name)
            set(name .. 'Bar1', 'H', double and 5 or 11)
            set(name .. 'Load', 'Text', double and '%1 | %2%' or '%1%')
            SKIN:Bang('!ShowMeterGroup', name)
            if not double then SKIN:Bang('!HideMeter', name .. 'Bar2') end
        else
            -- Hidden rows stay at the top, otherwise they would enlarge the window
            SKIN:Bang('!HideMeterGroup', name)
        end
    end

    local first, last = C.list[1], C.list[count]
    set('HeadP', 'Text', (hybrid and 'P-Cores' or 'Cores') .. (first and #first.threads > 1 and ': both threads' or ''))
    set('HeadE', 'Text', (hybrid and 'E-Cores' or 'Cores') .. (last and #last.threads > 1 and ': both threads' or ''))
    set('TempLabel', 'Text', hybrid and 'P temp' or 'Temp')
    set('ClockLabel', 'Text', hybrid and 'P clock' or 'Clock')
    for graph, color in pairs({ TempGraph = '172,109,248', ClockGraph = '172,109,248' }) do
        set(graph, 'LineColor2', hybrid and color or '0,0,0,0')
    end
    SKIN:Bang(hybrid and '!ShowMeterGroup' or '!HideMeterGroup', 'SecondKind')

    local bottom = TOP + (rows - 1) * ROW
    for name, distance in pairs(below) do set(name, 'Y', bottom + distance) end
    set('Footer', 'Y', bottom + 22 + BOTTOM - 24)
    D.setHeight(bottom + 22 + BOTTOM)
end

local function temperatureColor(v, normal)
    return D.level(v, var('CPUTempYellowStarts'), var('CPUTempRedStarts'), normal)
end

-- P-cores (all cores if there is only one kind) and E-cores. Many AMD CPUs have only one temperature for all cores.
local function highest()
    return C.highest('temp', 1, C.fast) or C.now.temperature, C.highest('clock', 1, C.fast),
        C.highest('temp', C.fast + 1), C.highest('clock', C.fast + 1)
end

local function show()
    local now = C.now
    local pTemp, pClock, eTemp, eClock = highest()

    set('LoadValue', 'Text', D.format('%.0f%%', value('CPUavg')))
    set('LoadValue2', 'Text', D.format('%.0f%%', value('CPUbusiest')))
    set('LoadRange', 'Text', D.highest('load', '%.0f%%'))
    set('TempValue', 'Text', D.format('%.0f\176C', pTemp))
    set('TempValue', 'FontColor', temperatureColor(pTemp))
    set('TempValue2', 'Text', D.format('%.0f\176C', eTemp))
    set('TempRange', 'Text', D.rangeText('temp', '%.0f', true))
    set('ClockValue', 'Text', D.format(C.slow > 0 and '%.2f' or '%.2f GHz', pClock and pClock / 1000))
    set('ClockValue2', 'Text', D.format('%.2f GHz', eClock and eClock / 1000))
    set('ClockRange', 'Text', D.rangeText('clock', '%.2f'))
    set('PowerValue', 'Text', D.format('%.0f W', now.power))
    set('PowerRange', 'Text', D.rangeText('power', '%.0f', true))

    for i, core in ipairs(C.list) do
        local name = 'Core' .. i
        set(name .. 'Clock', 'Text', D.format('%.2f', now.clock[i] and now.clock[i] / 1000))
        set(name .. 'Temp', 'Text', D.format('%.0f\176C', now.temp[i]))
        set(name .. 'Temp', 'FontColor', temperatureColor(now.temp[i]))
        set(name .. 'Max', 'Text', D.format('%.0f\176C', D.max(name)))
        set(name .. 'Max', 'FontColor', temperatureColor(D.max(name), var('textColorDark')))
        for t = 1, math.min(2, #core.threads) do
            set(name .. 'Bar' .. t, 'BarColor', D.level(value(name .. 'T' .. t), var('YellowStarts'), var('RedStarts'), var('GreenColor')))
        end
    end
    D.programs('Top', 8, '%.1f%%')
    set('UptimeNow', 'Text', D.measure('Uptime'):GetStringValue())
end

function ReadTopology() C.readTopology() end
function ReadSensors() C.readSensors() end
function Offline() C.offline() end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    C = dofile(SKIN:GetVariable('ROOTCONFIGPATH') .. 'CPUdash\\Cores.lua')(SKIN, D)
    set, value, var, D.show = D.set, D.value, D.var, show
    D.rows({
        { 'Voltage', function() return C.now.voltage end, '%.2f V', '%.2f' },
        { 'CoresPower', function() return C.now.coresPower end, '%.0f W', '%.0f' },
        { 'Margin', function() return C.now.margin end, '%.0f\176C', '%.0f' },
        { 'Pump', function() return C.now.pump end, '%.0f rpm', '%.0f' },
        { 'Fan', function() return C.now.fan end, '%.0f rpm', '%.0f' },
        { 'Processes', function() return value('Processes') end, '%.0f', '%.0f' },
        { 'Threads', function() return value('Threads') end, '%.0f', '%.0f' }
    })
end

-- The positions in CPUdetails.ini are written for 8 rows of cores
local function readBelow()
    below = {}
    local last = TOP + 7 * ROW
    local function add(name)
        local meter = SKIN:GetMeter(name)
        if meter then below[name] = tonumber(meter:GetOption('Y')) - last end
    end
    add('TopHead')
    add('TopHeadValue')
    for i = 1, 8 do for _, part in ipairs({ 'Bar', 'Name', 'Value' }) do add('Top' .. i .. part) end end
    for _, row in ipairs({ 'VoltageTable', 'Voltage', 'CoresPower', 'Margin', 'Pump', 'Fan', 'Processes', 'Threads', 'Uptime' }) do
        for _, part in ipairs({ 'Head', 'Name', 'Now', 'Range' }) do add(row .. part) end
    end
end

function Update()
    if not below then
        readBelow()
        SKIN:Bang('!HideMeterGroup', 'Cores')
    end
    if C.update() then layout() end
    if not D.lhm then C.readHWiNFO() end

    local pTemp, pClock, eTemp, eClock = highest()
    D.graph('PTemp', pTemp)
    D.graph('ETemp', eTemp)
    D.graph('PClock', pClock)
    D.graph('EClock', eClock)
    D.graph('Power', C.now.power)

    D.track('load', value('CPUavg'))
    D.track('temp', pTemp)
    D.track('clock', pClock and pClock / 1000)
    D.track('power', C.now.power)
    for i = 1, #C.list do D.track('Core' .. i, C.now.temp[i]) end
    return D.update()
end

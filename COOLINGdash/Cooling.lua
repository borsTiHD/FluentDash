-- Collects all fans and temperatures, shows the most important ones in this skin and sends all of them to the
-- details window. The sensor source is in @Resources\Sensors\<SensorSource>\Cooling.inc.

local FANS = 8                 -- places for fans in COOLINGdash.ini
local START = 20               -- temperature in degrees at which a circle is empty, it is full at the red limit
local HOLD = 3                 -- updates a problem stays in the title after it is gone, and a yellow one needs to get there

-- One circle per area. It shows the sensor of the area that is closest to its limit.
local AREAS = { 'CPU', 'GPU', 'HotSpot', 'RAM', 'Drives', 'Board' }

-- { key, group and name in the details window, value, yellow and red limit, area of the circle }
local temps = {}
-- { key, name, rpm, percent = share of the highest speed, stopped = fault, off = GPU fan that does not run }
local fans = {}
local offline = false
local spinning = {}            -- fans that have been running, so that a stopped fan is noticed
local light, colors = {}, {}   -- circle -> brightness of its area (0 to 1) and color
local warm = 0                 -- updates in a row with a yellow or red temperature
local problem                  -- { name, value or nil for a stopped fan, red, hold }
local D, set, var, send

-- Details window, see OnRefreshAction in COOLINGdash.ini
local details = false
function Details(loaded) details = loaded end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    set, var = D.set, D.var
    send = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'COOLINGdash\\Details')
    for i = 1, #AREAS do light[i] = 0 end
end

---------------------------------------------------------------- Sensors

local function addTemp(key, group, name, value, limits, area)
    local yellow, red = tonumber(var(limits .. 'TempYellowStarts')), tonumber(var(limits .. 'TempRedStarts'))
    temps[#temps + 1] = { key = key, group = group, name = name, value = value, yellow = yellow, red = red, area = area }
end

-- expected = the fan is always shown, others only after they have been running
local function addFan(key, name, rpm, percent, expected)
    if rpm > 0 then spinning[key] = true end
    if spinning[key] or expected then
        fans[#fans + 1] = { key = key, name = name, rpm = rpm, percent = math.min(percent, 100) }
    end
    return fans[#fans]
end

local function addBoardFan(key, name, rpm, pump)
    local highest = tonumber(var(pump and 'PumpMaxSpeed' or 'FanMaxSpeed'))
    if pump then rpm = rpm * tonumber(var('PumpRpmFactor')) end
    return key, name, rpm, rpm / highest * 100
end

-- "a|b|c" -> { 'a', 'b', 'c' }
local function list(text)
    local parts = {}
    for part in (text .. '|'):gmatch('([^|]*)|') do parts[#parts + 1] = part:match('^%s*(.-)%s*$') end
    return parts
end

-- Chip on the mainboard. "-" in the list of names hides a sensor.
local function readBoard(sensors)
    local tempNames, fanNames = list(var('BoardTempNames')), list(var('BoardFanNames'))
    for _, s in ipairs(sensors) do
        local kind, number = s.id:match('/(%a+)/(%d+)$')
        number = tonumber(number)
        if kind == 'temperature' then
            local name = tempNames[number + 1] or s.name
            -- An unused connection shows nonsense like -55 or 127
            if name ~= '-' and s.value > 0 and s.value < 120 then
                addTemp('board' .. number, 'Board', name, s.value, name:find('^System') and 'System' or 'Board', 'Board')
            end
        elseif kind == 'fan' then
            local name = fanNames[number + 1] or s.name
            local pump, expected = s.id == var('LHM-MOBO-PUMP-Fan'), s.id == var('LHM-MOBO-SYS1-Fan')
            if name ~= '-' then
                local key, label, rpm, percent = addBoardFan('board' .. number, name, s.value, pump)
                local fan = addFan(key, label, rpm, percent, pump or expected)
                if fan and fan.key == key then fan.stopped = rpm == 0 end
            end
        end
    end
end

local function readCPU(sensors)
    local highest, eCores, average, package
    for _, s in ipairs(sensors) do
        if s.id:find('/temperature/') and not s.name:find('Distance') then
            highest = math.max(highest or 0, s.value)
            if s.name:find('^E%-Core') then eCores = math.max(eCores or 0, s.value) end
            if s.name == 'Core Average' then average = s.value elseif s.name == 'CPU Package' then package = s.value end
        end
    end
    if highest then addTemp('cpu', 'CPU', 'Hottest core', highest, 'CPU', 'CPU') end
    if eCores then addTemp('cpuE', 'CPU', 'Hottest E-core', eCores, 'CPU') end
    if average then addTemp('cpuAverage', 'CPU', 'Average', average, 'CPU') end
    if package then addTemp('cpuPackage', 'CPU', 'Package', package, 'CPU') end
end

local function readGPU(number, sensors)
    local control, core, hotSpot = {}, nil, nil
    for _, s in ipairs(sensors) do
        if s.id:find('/control/') then control[s.name] = s.value end
    end
    for _, s in ipairs(sensors) do
        if s.id:find('/temperature/') and s.value > 0 then
            if s.name == 'GPU Core' then core = s.value addTemp('gpu', 'GPU', 'Chip', core, 'GPU', 'GPU')
            elseif s.name == 'GPU Hot Spot' then hotSpot = s.value addTemp('hotSpot', 'GPU', 'Hot spot', hotSpot, 'GPUHot', 'HotSpot')
            elseif s.name == 'GPU Memory Junction' then addTemp('vram', 'GPU', 'Memory', s.value, 'GPUHot') end
        elseif s.id:find('/fan/') then
            -- The fans of a GPU are allowed to stop
            addFan('gpu' .. number .. s.name, s.name, s.value, control[s.name] or s.value / tonumber(var('FanMaxSpeed')) * 100, true).off = s.value == 0
        end
    end
    -- A large gap between chip and hot spot is a sign of a badly seated cooler or old thermal paste
    if core and hotSpot then temps[#temps + 1] = { key = 'gap', group = 'GPU', name = 'Hot spot gap', value = hotSpot - core } end
end

local function readDrive(id, name, sensors)
    local value, limit
    for _, s in ipairs(sensors) do
        if s.id:find('/temperature/0$') then value = s.value elseif s.id:find('/temperature/10$') then limit = s.value end
    end
    if not value or value <= 0 then return end
    addTemp(id, 'Drives', (name:gsub('^Samsung ', ''):gsub('%s+%d+%s?[GT]B$', ''):gsub('^(ST%w+)%-%w+$', '%1')), value, id:find('^/hdd/') and 'HDD' or 'SSD', 'Drives')
    if limit and limit > 0 then temps[#temps].yellow, temps[#temps].red = limit - 10, limit end
end

-- LibreHardwareMonitor: called when data.json was downloaded
function ReadLHM()
    temps, fans, offline = {}, {}, false
    D.hardware('^/', function(id, name, sensors)
        if id:find('^/lpc/') then readBoard(sensors)
        elseif id:find('^/%a*cpu/') then readCPU(sensors)
        elseif id:find('^/gpu%-') then readGPU(id:match('%d+$') or '', sensors)
        elseif id:find('^/nvme/') or id:find('^/ssd/') or id:find('^/hdd/') then readDrive(id, name, sensors)
        elseif id:find('^/memory/dimm/') then
            for _, s in ipairs(sensors) do
                if s.id:find('/temperature/0$') then addTemp(id, 'RAM', 'Slot ' .. id:match('%d+$'), s.value, 'RAM', 'RAM') end
            end
        end
    end)
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    temps, fans, offline = {}, {}, true
end

-- HWiNFO: measureCooling1, 2, ... with the options Kind and Label, see Cooling.inc
local function readHWiNFO()
    temps, fans = {}, {}
    local i, cpu = 1, nil
    while SKIN:GetMeasure('measureCooling' .. i) do
        local measure = SKIN:GetMeasure('measureCooling' .. i)
        local value, kind, label, key = measure:GetValue(), measure:GetOption('Kind'), measure:GetOption('Label'), 'hwinfo' .. i
        if kind == 'Fan' or kind == 'Pump' then
            local _, _, rpm, percent = addBoardFan(key, label, value, kind == 'Pump')
            if spinning[key] or rpm > 0 then addFan(key, label, rpm, percent).stopped = rpm == 0 end
        elseif value > 0 then
            if kind == 'CPU' then cpu = math.max(cpu or 0, value)
            elseif kind == 'GPU' then addTemp('gpu', 'GPU', label, value, 'GPU', 'GPU')
            elseif kind == 'SSD' or kind == 'HDD' then addTemp(key, 'Drives', label, value, kind, 'Drives') end
        end
        i = i + 1
    end
    if cpu then addTemp('cpu', 'CPU', 'Hottest core', cpu, 'CPU', 'CPU') end
    offline = #temps == 0
end

---------------------------------------------------------------- Skin

-- Share of the way from START to the red limit
local function share(t) return math.max(0, math.min((t.value - START) / (t.red - START), 1)) end

local function showArea(i, area)
    local worst
    local tip = {}
    for _, t in ipairs(temps) do
        if t.area == area then
            if not worst or share(t) > share(worst) then worst = t end
            tip[#tip + 1] = string.format('%s: %.0f\176C (red from %.0f\176C)', t.name, t.value, t.red)
        end
    end
    local cell = 'Area' .. i
    local value = worst and worst.value
    local hot, tooHot = worst and value >= worst.yellow, worst and value >= worst.red
    D.track(area, value)
    D.graph(cell, worst and share(worst) * 100)
    set(cell .. 'Ring', 'LineColor', worst and D.level(value, worst.yellow, worst.red, var('GreenColor')) or '0,0,0,1')
    set(cell .. 'Value', 'Text', D.format('%.0f\176', value))
    set(cell .. 'Max', 'Text', D.max(area) and string.format('max %.0f', D.max(area)) or '')

    -- A hot area lights up at once and fades out within a few updates
    if hot then colors[i] = tooHot and '235,85,70' or '255,201,14' end
    light[i] = math.max(tooHot and 1 or hot and 0.5 or 0, light[i] * 0.4)
    if light[i] < 0.1 then light[i] = 0 end
    set(cell, 'Shape', string.format('Rectangle 0.5,0.5,51,83,6 | Fill Color %s,%.0f | StrokeWidth 1 | Stroke Color %s,%.0f',
        colors[i] or '0,0,0', light[i] > 0 and 70 * light[i] or 1, colors[i] or '0,0,0', 220 * light[i]))
    set(cell .. 'Label', 'FontColor', var(light[i] > 0 and 'textColor' or 'textColorDark'))
    set(cell, 'ToolTipText', table.concat(tip, '#CRLF#'))
end

local function showFans()
    for i = 1, FANS do
        local fan, place = fans[i], 'Fan' .. i
        -- Hidden fans stay in the corner, otherwise they would enlarge the window
        local x, y = fan and (i % 2 == 1 and 20 or 185) or 0, fan and 158 + math.floor((i - 1) / 2) * 24 or 0
        set(place .. 'Name', 'X', tostring(x))
        set(place .. 'Name', 'Y', tostring(y))
        set(place .. 'Name', 'Text', fan and fan.name or '')
        set(place .. 'Value', 'X', tostring(fan and x + 155 or 0))
        set(place .. 'Value', 'Y', tostring(y))
        set(place .. 'Value', 'Text', fan and (fan.stopped and 'stopped' or fan.off and 'off' or string.format('%.0f rpm', fan.rpm)) or '')
        set(place .. 'Value', 'FontColor', var(fan and (fan.stopped and 'RedColor' or fan.off and 'textColorDark') or 'textColor'))
        set(place .. 'Bar', 'X', tostring(x))
        set(place .. 'Bar', 'Y', tostring(fan and y + 9 or 0))
        set(place .. 'Bar', 'Shape', string.format('Rectangle 0,0,%d,3 | Fill Color #barBGColor# | StrokeWidth 0', fan and 155 or 0))
        set(place .. 'Bar', 'Shape2', string.format('Rectangle 0,0,%.0f,3 | Fill Color #highlightColor# | StrokeWidth 0', fan and 1.55 * fan.percent or 0))
    end
    set('Background', 'H', tostring(152 + math.max(1, math.ceil(math.min(#fans, FANS) / 2)) * 24 + 10))
end

-- The biggest problem of all sensors is shown in the title. A yellow temperature has to last, the CPU has short peaks.
local function findProblem()
    local found
    for _, t in ipairs(temps) do
        if t.area and t.value >= t.yellow and (not found or share(t) > found.share) then
            local name = t.group == 'GPU' and t.name == 'Chip' and 'GPU' or t.name == 'Hot spot' and 'GPU hot spot' or t.group == 'CPU' and 'CPU'
                or t.group == 'RAM' and 'RAM' or t.name
            found = { name = name, value = t.value, red = t.value >= t.red, share = share(t), hold = HOLD }
        end
    end
    warm = found and warm + 1 or 0
    if found and not found.red and warm < HOLD then found = nil end
    for _, fan in ipairs(fans) do
        if fan.stopped then found = { name = fan.name, red = true, share = 2, hold = HOLD } end
    end
    if found then problem = found
    elseif problem then
        problem.hold = problem.hold - 1
        if problem.hold <= 0 or offline then problem = nil end
    end
end

function Update()
    if not D.lhm then readHWiNFO() end
    for i, area in ipairs(AREAS) do showArea(i, area) end
    showFans()
    findProblem()
    local state = offline and 'no sensor data' or #temps == 0 and '...' or 'all fine'
    if problem then state = problem.name .. (problem.value and string.format(' %.0f\176C', problem.value) or ' stopped') end
    set('Title', 'Text', 'COOLING: ' .. state)
    set('Title', 'FontColor', var(problem and (problem.red and 'RedColor' or 'YellowColor') or 'textColorDark'))
    if details then send({ temps = temps, fans = fans, problem = problem, offline = offline }) end
    D.update()
    return #temps
end

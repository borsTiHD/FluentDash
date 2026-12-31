-- Collects all fans and temperatures, shows the most important ones in this skin and sends all of them to the
-- details window. The download of the sensors is in @Resources\Sensors\LibreHardwareMonitor\Cooling.inc.
-- Radiator fans and coolant temperature of a Corsair cooler come from the sensor log of iCUE.

local FANS = 8                 -- places for fans in COOLINGdash.ini
local START = 20               -- temperature in degrees at which a circle is empty, it is full at the red limit
local HOLD = 3                 -- updates a problem stays in the title after it is gone, and a yellow one needs to get there

local LOG_TIMEOUT = 15         -- updates without a new line until the log of iCUE counts as stopped
local ZERO_RPM = 42            -- radiator fans may rest below this coolant temperature (iCUE preset "Zero RPM": 40)

-- One circle per area. It shows the sensor of the area that is closest to its limit.
-- An area without a sensor has no circle.
local AREAS = { 'CPU', 'Coolant', 'GPU', 'HotSpot', 'RAM', 'Drives', 'Board' }

-- { key, group and name in the details window, value, yellow and red limit, area of the circle }
local temps = {}
-- { key, name, rpm, percent = share of the highest speed, stopped = fault, off = resting, group = one line for several fans in this skin }
local fans = {}
local source = { temps = {}, fans = {} } -- values of LibreHardwareMonitor
local log = { idle = 0 }       -- log of iCUE: name, columns, size, idle = updates since the last new line, values = last line
local circles                  -- areas that have a circle, as text
local known = {}               -- areas that have had a sensor, so that they stay if LibreHardwareMonitor is closed
local cellWidth = 52           -- width of an area
local offline = false
local spinning = {}            -- fans that have been running, so that a stopped fan is noticed
local light, colors = {}, {}   -- circle -> brightness of its area (0 to 1) and color
local warm = 0                 -- updates in a row with a yellow or red temperature
local problem                  -- { name, value or nil for a stopped fan, red, hold }
local D, P, set, var, send
local board, graphics          -- find the sensors of LibreHardwareMonitor, see Board.lua and GPU.lua

-- Details window, see OnRefreshAction in COOLINGdash.ini
local details = false
function Details(loaded) details = loaded end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    set, var = D.set, D.var
    P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)
    send = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'COOLINGdash\\Details')
    board = dofile(SKIN:GetVariable('@') .. 'Sensors\\LibreHardwareMonitor\\Board.lua')(D)
    graphics = dofile(SKIN:GetVariable('@') .. 'Sensors\\LibreHardwareMonitor\\GPU.lua')(D)
    for i = 1, #AREAS do light[i] = 0 end
    if var('iCUELogFolder') ~= '' then
        SKIN:Bang('!EnableMeasure', 'measureLogFolder')
        SKIN:Bang('!EnableMeasure', 'measureLogName')
    end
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

-- Mainboard. A sensor whose meaning nobody knows is only shown in the details window, without limits.
local function readBoard()
    local boardTemps, boardFans = board.read()
    for _, t in ipairs(boardTemps) do
        if t.limits then addTemp(t.key, 'Board', t.name, t.value, t.limits, 'Board')
        else temps[#temps + 1] = { key = t.key, group = 'Board', name = t.name, value = t.value } end
    end
    for _, f in ipairs(boardFans) do
        local rpm = f.rpm * (f.pump and tonumber(var('PumpRpmFactor')) or 1)
        local fan = addFan(f.key, f.name, rpm, rpm / tonumber(var(f.pump and 'PumpMaxSpeed' or 'FanMaxSpeed')) * 100, f.expected)
        if fan and fan.key == f.key then fan.stopped, fan.off = rpm == 0 and not f.resting, f.resting end
    end
end

local function readCPU(sensors)
    local highest, eCores, average, package, cores
    for _, s in ipairs(sensors) do
        if s.id:find('/temperature/') and not s.name:find('Distance') then
            highest = math.max(highest or 0, s.value)
            cores = cores or s.name:find('Core #') ~= nil
            if s.name:find('^E%-Core') then eCores = math.max(eCores or 0, s.value) end
            if s.name == 'Core Average' then average = s.value elseif s.name == 'CPU Package' then package = s.value end
        end
    end
    if highest then addTemp('cpu', 'CPU', cores and 'Hottest core' or 'Temperature', highest, 'CPU', 'CPU') end
    if eCores then addTemp('cpuE', 'CPU', 'Hottest E-core', eCores, 'CPU') end
    if average then addTemp('cpuAverage', 'CPU', 'Average', average, 'CPU') end
    if package then addTemp('cpuPackage', 'CPU', 'Package', package, 'CPU') end
end

-- The first graphics card is the one GPUdash shows
local function readGPUs()
    for i, gpu in ipairs(graphics.list()) do
        local n, suffix = i == 1 and '' or i, i == 1 and '' or ' ' .. i
        if gpu.temp then addTemp('gpu' .. n, 'GPU', 'Chip' .. suffix, gpu.temp, 'GPU', 'GPU') end
        if gpu.hotSpot then addTemp('hotSpot' .. n, 'GPU', 'Hot spot' .. suffix, gpu.hotSpot, 'GPUHot', 'HotSpot') end
        if gpu.vramTemp then addTemp('vram' .. n, 'GPU', 'Memory' .. suffix, gpu.vramTemp, 'GPUHot') end
        for _, f in ipairs(gpu.fans) do
            -- The fans of a GPU are allowed to stop
            addFan('gpu' .. n .. f.name, f.name .. suffix, f.rpm, f.percent or f.rpm / tonumber(var('FanMaxSpeed')) * 100, true)
            fans[#fans].off, fans[#fans].group = f.rpm == 0, 'GPU Fans' .. suffix
        end
        -- A large gap between chip and hot spot is a sign of a badly seated cooler or old thermal paste
        if gpu.temp and gpu.hotSpot then
            temps[#temps + 1] = { key = 'gap' .. n, group = 'GPU', name = 'Hot spot gap' .. suffix, value = gpu.hotSpot - gpu.temp }
        end
    end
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
    -- The download may finish after LibreHardwareMonitor was closed
    if D.value('LHMProcess') < 1 then return end
    temps, fans, offline = {}, {}, false
    readBoard()
    readGPUs()
    D.hardware('^/', function(id, name, sensors)
        if id:find('^/%a*cpu/') then readCPU(sensors)
        elseif id:find('^/nvme/') or id:find('^/ssd/') or id:find('^/hdd/') then readDrive(id, name, sensors)
        elseif id:find('^/memory/dimm/') then
            for _, s in ipairs(sensors) do
                if s.id:find('/temperature/0$') then addTemp(id, 'RAM', 'Slot ' .. id:match('%d+$'), s.value, 'RAM', 'RAM') end
            end
        end
    end)
    source = { temps = temps, fans = fans }
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    source, offline = { temps = {}, fans = {} }, true
end

-- Newest log of iCUE: the first line has the names, every other line the time and the values, e.g.
--   Timestamp,"H150i RGB PRO XT Pumpe",...
--   10/3/2022 08:00:40,2655RPM,...
-- The names are in the language of iCUE. Only the end of the file is read, it can be large.
local function readLog()
    if var('iCUELogFolder') == '' then return end
    local name = SKIN:GetMeasure('measureLogName'):GetStringValue()
    if name ~= '' and name ~= log.name then log = { name = name, idle = LOG_TIMEOUT } end

    local file = log.name and io.open(var('iCUELogFolder') .. '\\' .. log.name, 'rb')
    local size = file and file:seek('end') or 0
    if file and size ~= log.size then
        if not log.columns then
            file:seek('set')
            log.columns = {}
            for column in (file:read('*l') or ''):gmatch('"([^"]*)"') do log.columns[#log.columns + 1] = column end
        end
        file:seek('set', math.max(0, size - 16384))
        local last = file:read('*a'):match('.*\n([^\n]+)\n[^\n]*$')
        -- An old log does not grow, so its values are never shown
        if log.size then log.idle = 0 end
        log.size, log.values = size, {}
        for value in (last or ''):gsub('^[^,]*,', ''):gmatch('[^,]+') do log.values[#log.values + 1] = value end
    else
        log.idle = log.idle + 1
        -- iCUE starts a new file when it is restarted
        if log.idle % LOG_TIMEOUT == 0 then SKIN:Bang('!CommandMeasure', 'measureLogFolder', 'Update') end
    end
    if file then file:close() end
end

-- Adds coolant and radiator fans. The pump is left out, the mainboard already shows it.
local function addCooler()
    if not log.values or log.idle >= LOG_TIMEOUT or #log.values ~= #log.columns then return end
    local coolant, speeds, spins = nil, {}, false
    for i, column in ipairs(log.columns) do
        local value, unit = log.values[i]:match('^(-?[%d.]+)(.*)$')
        value = tonumber(value)
        if value and column:find(var('iCUEDevice'), 1, true) == 1 then
            if unit:find('C%s*$') then coolant = value
            elseif unit:find('F%s*$') then coolant = (value - 32) / 1.8
            elseif unit:find('RPM') and not column:find('Pump') then
                speeds[#speeds + 1] = value
                spins = spins or value > 0
            end
        end
    end
    for i, rpm in ipairs(speeds) do
        addFan('radiator' .. i, 'Radiator ' .. i, rpm, rpm / tonumber(var('RadiatorMaxSpeed')) * 100, true)
        local fan, rests = fans[#fans], not spins and coolant and coolant < ZERO_RPM
        fan.group, fan.off, fan.stopped = 'Radiator', rpm == 0 and rests, rpm == 0 and not rests
    end
    if coolant then
        addTemp('coolant', 'Water', 'Coolant', coolant, 'Coolant', 'Coolant')
        for _, t in ipairs(temps) do
            -- A large gap between CPU and coolant is a sign of the pump, the thermal paste or the seat of the cooler
            if t.key == 'cpu' then temps[#temps + 1] = { key = 'waterGap', group = 'Water', name = 'CPU above it', value = t.value - coolant } break end
        end
    end
end

---------------------------------------------------------------- Skin

-- Called by the settings window, see CoolingShowTemps and CoolingShowFans in UserSettings.inc
function Toggle(part)
    P.toggle(part)
    circles = nil
    Update()
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

-- Share of the way from START to the red limit
local function share(t) return math.max(0, math.min((t.value - START) / (t.red - START), 1)) end

-- Places the circles, seven are a little smaller than six. Before the first values there is one for everything except the coolant.
local function placeAreas()
    local coolant, areas = false, {}
    for _, t in ipairs(temps) do
        coolant = coolant or t.area == 'Coolant'
        if t.area then known[t.area] = true end
    end
    for _, area in ipairs(AREAS) do
        if area == 'Coolant' then areas[area] = coolant or nil else areas[area] = known[area] or next(known) == nil or nil end
    end
    local count, key = 0, ''
    for _, area in ipairs(AREAS) do
        if areas[area] then count, key = count + 1, key .. area .. ' ' end
    end
    if key == circles then return end
    circles = key
    local small = count == #AREAS
    local width, place = small and 44 or 52, 0
    cellWidth = width
    for i, area in ipairs(AREAS) do
        local cell, visible = 'Area' .. i, P.shown('CoolingShowTemps') and areas[area] or false
        -- Hidden circles go to the top, otherwise they would keep the skin large
        for meter, y in pairs({ [''] = 54, RingBack = 81, Ring = 81, Value = 81, Label = 114, Max = 127 }) do
            set(cell .. meter, 'Y', tostring(visible and y or 0))
        end
        if visible then
            local x = math.floor(count > 1 and 20 + place * (320 - width) / (count - 1) + 0.5 or 180 - width / 2)
            place = place + 1
            set(cell, 'X', tostring(x))
            for _, meter in ipairs({ 'RingBack', 'Ring', 'Value', 'Label', 'Max' }) do
                set(cell .. meter, 'X', tostring(x + width / 2 + (meter == 'Value' and 1 or 0)))
            end
            for _, meter in ipairs({ 'RingBack', 'Ring' }) do
                set(cell .. meter, 'LineStart', small and '16' or '18')
                set(cell .. meter, 'LineLength', small and '20' or '23')
            end
            set(cell .. 'Value', 'FontSize', small and '9' or '10')
        end
        SKIN:Bang(visible and '!ShowMeterGroup' or '!HideMeterGroup', cell)
    end
end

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
    set(cell, 'Shape', not P.shown('CoolingShowTemps') and 'Rectangle 0,0,0,0 | StrokeWidth 0' or string.format('Rectangle 0.5,0.5,%d,83,6 | Fill Color %s,%.0f | StrokeWidth 1 | Stroke Color %s,%.0f',
        cellWidth - 1, colors[i] or '0,0,0', light[i] > 0 and 70 * light[i] or 1, colors[i] or '0,0,0', 220 * light[i]))
    set(cell .. 'Label', 'FontColor', var(light[i] > 0 and 'textColor' or 'textColorDark'))
    set(cell, 'ToolTipText', table.concat(tip, '#CRLF#'))
end

-- Fans of the same group share a line with their average speed, the tooltip shows each of them
local function groupedFans()
    local lines, groups = {}, {}
    for _, fan in ipairs(fans) do
        local group = fan.group and groups[fan.group]
        if group then
            local n = group.count
            group.name, group.count, group.off = fan.group, n + 1, group.off and fan.off
            group.rpm, group.percent = (group.rpm * n + fan.rpm) / (n + 1), (group.percent * n + fan.percent) / (n + 1)
            group.stopped = group.stopped or fan.stopped
        else
            group = { name = fan.name, rpm = fan.rpm, percent = fan.percent, stopped = fan.stopped, off = fan.off, count = 1, tip = {} }
            lines[#lines + 1] = group
            if fan.group then groups[fan.group] = group end
        end
        group.tip[#group.tip + 1] = string.format('%s: %.0f rpm', fan.name, fan.rpm)
    end
    return lines
end

local function showFans()
    local lines, top = P.shown('CoolingShowFans') and groupedFans() or {}, P.shown('CoolingShowTemps') and 158 or 66
    for i = 1, FANS do
        local fan, place = lines[i], 'Fan' .. i
        -- Hidden fans stay in the corner, otherwise they would enlarge the window
        local x, y = fan and (i % 2 == 1 and 20 or 185) or 0, fan and top + math.floor((i - 1) / 2) * 24 or 0
        set(place .. 'Name', 'X', tostring(x))
        set(place .. 'Name', 'Y', tostring(y))
        set(place .. 'Name', 'Text', fan and fan.name or '')
        local tip = fan and table.concat(fan.tip, '#CRLF#') or ''
        set(place .. 'Area', 'ToolTipText', tip)
        set(place .. 'Area', 'X', tostring(x))
        set(place .. 'Area', 'Y', tostring(fan and y - 8 or 0))
        set(place .. 'Area', 'Shape', string.format('Rectangle 0,0,%d,%d | Fill Color 0,0,0,1 | StrokeWidth 0', fan and 155 or 0, fan and 20 or 0))
        set(place .. 'Value', 'X', tostring(fan and x + 155 or 0))
        set(place .. 'Value', 'Y', tostring(y))
        set(place .. 'Value', 'Text', fan and (fan.stopped and 'stopped' or fan.off and 'off' or string.format('%.0f rpm', fan.rpm)) or '')
        set(place .. 'Value', 'FontColor', var(fan and (fan.stopped and 'RedColor' or fan.off and 'textColorDark') or 'textColor'))
        set(place .. 'Bar', 'X', tostring(x))
        set(place .. 'Bar', 'Y', tostring(fan and y + 9 or 0))
        set(place .. 'Bar', 'Shape', string.format('Rectangle 0,0,%d,3 | Fill Color #barBGColor# | StrokeWidth 0', fan and 155 or 0))
        set(place .. 'Bar', 'Shape2', string.format('Rectangle 0,0,%.0f,3 | Fill Color #highlightColor# | StrokeWidth 0', fan and 1.55 * fan.percent or 0))
    end
    local height = top - 6 + math.max(1, math.ceil(math.min(#lines, FANS) / 2)) * 24 + 10
    if not P.shown('CoolingShowFans') then height = P.shown('CoolingShowTemps') and 152 or 60 end
    SKIN:Bang('!SetVariable', 'BackgroundHeight', height)
end

-- The biggest problem of all sensors is shown in the title. A yellow temperature has to last, the CPU has short peaks.
local function findProblem()
    local found
    for _, t in ipairs(temps) do
        if t.area and t.value >= t.yellow and (not found or share(t) > found.share) then
            local name = t.key:find('^gpu') and t.name:gsub('^Chip', 'GPU') or t.key:find('^hotSpot') and 'GPU h' .. t.name:sub(2) or t.group == 'CPU' and 'CPU'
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
    -- Copies, so that the values of the cooler are not added twice
    temps, fans = {}, {}
    for i, t in ipairs(source.temps) do temps[i] = t end
    for i, f in ipairs(source.fans) do fans[i] = f end
    readLog()
    addCooler()
    placeAreas()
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

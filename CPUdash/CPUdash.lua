-- Fills CPUdash: one tile per core, colors, sensor values and the height of the skin.
-- Cores.lua finds the cores and reads the sensors. The details window gets the sensor values, too.

local TOP = 164                 -- first row of tiles
local ROW = 17                  -- distance between two rows
local LARGE = 16                -- up to this number the P-cores (or the cores of a CPU with only one kind) get large tiles
local H, C, set, var, send
local P                         -- parts that are visible, see CPUShowCores and CPUShowTop in UserSettings.inc
local width = {}                -- width of the tile of every core, large tiles also show clock and temperature
local temps                     -- the cores have temperatures of their own

local LARGE_W, SMALL_W = 157, 77

local function tile(i, x, y, w)
    local name = 'Core' .. i
    width[i] = w
    set(name .. 'Graph', 'X', x)
    set(name .. 'Graph', 'Y', y)
    set(name .. 'Graph', 'W', w)
    set(name .. 'Name', 'Text', C.list[i].name)
    set(name .. 'Name', 'X', x + 5)
    set(name .. 'Load', 'X', w == LARGE_W and x + 54 or x + 72)
    for _, part in ipairs({ 'Name', 'Load', 'Clock', 'Temp' }) do
        if part == 'Name' or part == 'Load' or i <= LARGE then set(name .. part, 'Y', y + 7) end
    end
    SKIN:Bang('!ShowMeterGroup', name)
    if i <= LARGE then
        -- Also in a small tile, a hidden meter further to the right would enlarge the skin
        set(name .. 'Clock', 'X', x + 72)
        set(name .. 'Temp', 'X', w == LARGE_W and x + 152 or x + 72)
        SKIN:Bang(w == LARGE_W and '!ShowMeter' or '!HideMeter', name .. 'Clock')
        SKIN:Bang(w == LARGE_W and '!ShowMeter' or '!HideMeter', name .. 'Temp')
    end
end

-- Hidden meters go to the top left corner, otherwise they would keep the skin large
local function hide(group, names)
    SKIN:Bang('!HideMeterGroup', group)
    for _, name in ipairs(names) do
        if SKIN:GetMeter(name) then
            set(name, 'X', 0)
            set(name, 'Y', 0)
        end
    end
end

-- Large tiles in two columns from top to bottom, below them small tiles in four columns from left to right.
-- Returns the lower edge of the tiles.
local function placeCores()
    local count = #C.list
    local large = C.fast <= LARGE and C.fast or 0
    local rows, y = math.ceil(large / 2), TOP
    for i = 1, large do
        tile(i, i <= rows and 20 or 183, y + (i - 1) % rows * ROW, LARGE_W)
    end
    y = y + rows * ROW
    if large > 0 and count > large then y = y + 3 end
    for i = large + 1, count do
        local n = i - large - 1
        tile(i, 20 + n % 4 * 81, y + math.floor(n / 4) * ROW, SMALL_W)
    end
    return y + math.ceil((count - large) / 4) * ROW - 2
end

local function layout()
    local bottom = TOP - 11     -- lower edge of the fan bar
    local cores = P.shown('CPUShowCores') and #C.list or 0
    if cores > 0 then bottom = placeCores() end
    for i = cores + 1, C.places do
        local name = 'Core' .. i
        hide(name, { name .. 'Graph', name .. 'Name', name .. 'Load', name .. 'Clock', name .. 'Temp' })
    end

    local top = cores > 0 and bottom + 7 or TOP
    for i = 1, 3 do
        local name, y = 'Top' .. i, top + (i - 1) * 18
        if P.shown('CPUShowTop') then
            set(name .. 'Bar', 'X', 20)
            set(name .. 'Bar', 'Y', y)
            set(name .. 'Name', 'X', 26)
            set(name .. 'Name', 'Y', y + 8)
            set(name .. '%', 'X', 334)
            set(name .. '%', 'Y', y + 8)
            bottom = y + 16
        else
            hide('Top', { name .. 'Bar', name .. 'Name', name .. '%' })
        end
    end
    if P.shown('CPUShowTop') then SKIN:Bang('!ShowMeterGroup', 'Top') end
    SKIN:Bang('!SetVariable', 'BackgroundHeight', bottom + 14)
end

-- Called by the settings window: shows or hides a part (CPUShowCores or CPUShowTop) and remembers it. Without a refresh, so the history is kept.
function Toggle(part)
    P.toggle(part)
    layout()
    Update()
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

local function loadColor(value) return H.level(value, var('YellowStarts'), var('RedStarts'), var('GreenColor')) end
local function tempColor(value) return H.level(value, var('CPUTempYellowStarts'), var('CPUTempRedStarts')) end

function ReadTopology() C.readTopology() end

-- Sensor values for the details window, they are sent after every download
local function publish() send(C.now) end

function ReadSensors()
    C.readSensors()
    publish()
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    C.offline()
    publish()
end

function Initialize()
    H = dofile(SKIN:GetVariable('@') .. 'Helpers.lua')(SKIN)
    C = dofile(SKIN:GetVariable('ROOTCONFIGPATH') .. 'CPUdash\\Cores.lua')(SKIN, H)
    set, var = H.set, H.var
    send, Details = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'CPUdash\\Details', publish)
    P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)
end

function Update()
    if temps == nil then
        temps = true
        SKIN:Bang('!HideMeterGroup', 'Cores')
    end
    if C.update() then layout() end

    local now, hottest = C.now, C.highest('temp')
    -- CPUs without a temperature per core (many of AMD): the tiles show the clock in its place
    if next(now.clock) then temps = hottest ~= nil end

    for i = 1, P.shown('CPUShowCores') and #C.list or 0 do
        local name = 'Core' .. i
        if width[i] == LARGE_W then
            set(name .. 'Clock', 'Text', H.format('%.2f GHz', now.clock[i] and now.clock[i] / 1000))
            set(name .. 'Clock', 'X', (i <= math.ceil(C.fast / 2) and 20 or 183) + (temps and 112 or 152))
            set(name .. 'Temp', 'Text', temps and H.format('%.0f \176C', now.temp[i]) or '')
            set(name .. 'Temp', 'FontColor', tempColor(now.temp[i]))
        end
    end

    set('CPUavgcircle', 'LineColor', loadColor(H.value('CPUavg')))
    set('CPUTempText', 'Text', hottest and 'Hottest Core' or 'Temperature')
    set('CPUTemp', 'Text', H.format('%.0f \176C', hottest or now.temperature))
    set('CPUTemp', 'FontColor', tempColor(hottest or now.temperature))
    set('CPUPower', 'Text', H.format('%.0f W', now.power))
    set('CPUVoltage', 'Text', H.format('%.2f V', now.voltage))
    set('PUMPfanRPM', 'Text', H.format('%.0f rpm', now.pump))
    if now.fanName then set('SYS1fanText', 'Text', now.fanName) end
    set('SYS1fanRPM', 'Text', H.format('%.0f rpm', now.fan))
    H.graph('Pump', now.pump)
    H.graph('Fan', now.fan)
    return #C.list
end

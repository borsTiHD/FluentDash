-- Values for the details window of COOLINGdash. Everything that is not special to it is in @Resources\Details\Details.lua.
-- Cooling.lua of COOLINGdash reads the sensors, this script gets them through Receive().

local COLUMNS = { L = { 'Fans', 'CPU', 'GPU' }, R = { 'Water', 'Drives', 'Board', 'RAM' } }
local TITLES = { Fans = 'Fans', CPU = 'CPU', GPU = 'Graphics card', Water = 'Water cooling', Drives = 'Drives', Board = 'Mainboard', RAM = 'RAM' }
local PLACES = 22              -- lines per column in COOLINGdetails.ini
local TOP, LINE, GAP = 240, 17, 8
local WAIT = 15                -- updates to wait for the coolant before the graph shows the average of the CPU instead

local cooling = { temps = {}, fans = {} }
local updates, coolant = 0, false -- coolant = the second line of the CPU graph is the coolant
local set, var

-- Called by Cooling.lua
function Receive(values)
    cooling = values
end

-- Bar of a line: position, share in percent and color, no color = no bar
local function bar(place, y, percent, color)
    set(place .. 'Bar', 'Y', tostring(y))
    set(place .. 'Bar', 'Shape', 'Rectangle 0,0,40,4 | StrokeWidth 0 | Fill Color ' .. (color and '#barBGColor#' or '0,0,0,0'))
    set(place .. 'Bar', 'Shape2', string.format('Rectangle 0,0,%.1f,4 | StrokeWidth 0 | Fill Color %s', 0.4 * math.max(0, math.min(percent or 0, 100)), color or '0,0,0,0'))
end

local function line(place, y, name, now, range, nameColor, nowColor)
    for kind, content in pairs({ Name = name, Now = now, Range = range }) do
        set(place .. kind, 'Text', content)
        set(place .. kind, 'Y', tostring(y))
    end
    set(place .. 'Name', 'FontColor', nameColor)
    set(place .. 'Now', 'FontColor', nowColor)
end

local function tables()
    local text, dark, bottom = var('textColor'), var('textColorDark'), TOP
    for column, groups in pairs(COLUMNS) do
        local place, y = 0, TOP
        local function nextLine() place = place + 1 return column .. place end
        for _, group in ipairs(groups) do
            local lines = {}
            if group == 'Fans' then
                for _, f in ipairs(cooling.fans) do
                    lines[#lines + 1] = { f.name, f.stopped and 'stopped' or f.off and 'off' or string.format('%.0f rpm', f.rpm), D.rangeText('fan ' .. f.key, '%.0f'),
                        f.percent, var('highlightColor'), f.stopped and var('RedColor') or f.off and dark or text }
                end
            else
                for _, t in ipairs(cooling.temps) do
                    if t.group == group then
                        lines[#lines + 1] = { t.name, string.format('%.0f\176C', t.value), D.rangeText(t.key, '%.0f'),
                            t.red and (t.value - 20) / (t.red - 20) * 100, t.red and D.level(t.value, t.yellow, t.red, var('GreenColor')),
                            t.red and D.level(t.value, t.yellow, t.red) or text }
                    end
                end
            end
            -- Some mainboards have a lot of sensors
            while place + #lines >= PLACES do table.remove(lines) end
            if #lines > 0 then
                if place > 0 then y = y + GAP end
                local head = nextLine()
                line(head, y, TITLES[group], 'Now', 'Lowest - highest', dark, dark)
                bar(head, y)
                for _, l in ipairs(lines) do
                    y = y + LINE
                    local p = nextLine()
                    line(p, y, l[1], l[2], l[3], text, l[6])
                    bar(p, y - 2, l[4], l[5])
                end
                y = y + LINE
            end
        end
        bottom = math.max(bottom, y)
        -- Unused lines stay at the top, otherwise they would enlarge the window
        for i = place + 1, PLACES do
            line(column .. i, 0, '', '', '', text, text)
            bar(column .. i, 0)
        end
    end
    set('Footer', 'Y', tostring(bottom + 14))
    D.setHeight(bottom + 38)
end

local function temp(key)
    for _, t in ipairs(cooling.temps) do if t.key == key then return t end end
end

-- Hottest sensor of a group whose name begins with the text, without the ones nobody knows the meaning of
local function hottest(group, name)
    local found
    for _, t in ipairs(cooling.temps) do
        if t.group == group and t.red and t.name:find('^' .. name) and (not found or t.value > found.value) then found = t end
    end
    return found
end

local function graphs()
    local caseFan, gpuFan
    for _, f in ipairs(cooling.fans) do
        if f.key:find('^gpu') then gpuFan = gpuFan or f elseif not f.key:find('^radiator') and not f.name:find('Pump') then caseFan = caseFan or f end
    end
    return {
        CPU = temp('cpu'), CPU2 = temp(coolant and 'coolant' or 'cpuAverage'), GPU = temp('gpu'), GPU2 = temp('hotSpot'),
        Case = hottest('Board', 'System') or hottest('Board', ''), Case2 = hottest('RAM', ''), Fan = caseFan, Fan2 = gpuFan
    }
end

local function show()
    local g = graphs()
    for _, key in ipairs({ 'CPU', 'GPU', 'Case' }) do
        for _, n in ipairs({ '', '2' }) do
            local t = g[key .. n]
            set(key .. 'Value' .. n, 'Text', D.format('%.0f\176C', t and t.value))
            set(key .. 'Value' .. n, 'FontColor', t and D.level(t.value, t.yellow, t.red) or var('textColor'))
        end
    end
    set('CPULabel2', 'Text', coolant and 'Coolant' or 'Average')
    set('CPURange', 'Text', D.highest('cpu', '%.0f'))
    set('GPURange', 'Text', D.highest('hotSpot', '%.0f'))
    set('CaseLabel', 'Text', g.Case and not g.Case.name:find('^System') and 'Board' or 'System')
    set('FanLabel', 'Text', g.Fan and (g.Fan.name:match('^SYS Fan') or g.Fan.name:match('^CPU Fan') or 'Fan') or 'SYS Fan')
    set('CaseRange', 'Text', D.highest('graph Case', '%.0f'))
    set('FanValue', 'Text', D.format('%.0f', g.Fan and g.Fan.rpm))
    set('FanValue2', 'Text', D.format('%.0f rpm', g.Fan2 and g.Fan2.rpm))
    set('FanRange', 'Text', D.highest('graph Fan2', '%.0f'))
    tables()

    local p = cooling.problem
    local state = cooling.offline and 'no sensor data' or 'all fine'
    if p then state = p.name .. (p.value and string.format(' %.0f\176C', p.value) or ' stopped') end
    set('Title', 'Text', 'COOLING: ' .. state)
    set('Title', 'FontColor', var(p and (p.red and 'RedColor' or 'YellowColor') or 'textColorDark'))
end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    set, var, D.show = D.set, D.var, show
end

function Update()
    -- Once there was a coolant temperature the graph stays with it, so that it does not mix two sensors
    updates = updates + 1
    if temp('coolant') then coolant = 'seen' elseif coolant ~= 'seen' then coolant = var('iCUELogFolder') ~= '' and updates <= WAIT end
    if coolant and not temp('coolant') then D.graph('GraphCPU2', 0) end
    for key, sensor in pairs(graphs()) do
        D.graph('Graph' .. key, sensor.value or sensor.rpm)
        D.track('graph ' .. key, sensor.value or sensor.rpm)
    end
    for _, t in ipairs(cooling.temps) do D.track(t.key, t.value) end
    for _, f in ipairs(cooling.fans) do D.track('fan ' .. f.key, f.rpm) end
    return D.update()
end

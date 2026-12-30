-- Shared by all details windows: shows, hides, places and zooms the window, remembers the lowest and highest values
-- and writes the texts. A pinned window stays open and can be moved. Texts are only written while the window is visible.
--
-- D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
-- The window defines D.show() and calls D.update() once per update. D.graphs are the graphs in its option Graphs (Graph.lua),
-- they collect their values all the time, but are only drawn while the window is visible.

return function(SKIN)
    local D = { visible = false, pinned = false }

    local SKIP = 3                 -- the first values after the start are not valid yet
    local GAP = 10                 -- distance to the skin next to the window
    local MIN_ZOOM = 0.5           -- smallest zoom of the mouse wheel
    local BUTTONS, CLOSE, PIN = 46, 34, 62  -- height of the buttons, distance of their left edges to the right edge

    local range, rows, shown = {}, {}, {}
    local updates, since = 0, os.date('%H:%M')
    local width, height = tonumber(SKIN:GetVariable('DetailsWidth')), tonumber(SKIN:GetVariable('DetailsHeight'))
    local zoom = 1                 -- zoom of Rainmeter for this window (1.5 = 150 %), saved in Rainmeter.ini
    local wanted, steps = zoom, 0  -- zoom after the last step of the wheel, steps that are not applied yet
    local preferred, limited       -- zoom the user has chosen, smaller zoom that was set because the screen is too small
    local anchor                   -- position and width of the skin that opened the window
    local focused, lost = false    -- the window has the focus, time when it was closed because of the focus

    -- Skins also use the helpers of this file, they have no option Graphs
    local graphs = SELF:GetOption('Graphs')
    if graphs ~= '' then D.graphs = dofile(SKIN:GetVariable('@') .. 'Graph\\Graph.lua')(SKIN, graphs) end

    ---------------------------------------------------------------- Helpers

    function D.var(name) return SKIN:GetVariable(name, '') end
    function D.measure(name) return SKIN:GetMeasure('measure' .. name) end
    function D.value(name) return D.measure(name):GetValue() end
    function D.since() return since end

    -- Only sends changes
    function D.set(section, option, value)
        local key = section .. '|' .. option
        if shown[key] ~= value then
            shown[key] = value
            SKIN:Bang('!SetOption', section, option, value)
        end
    end

    function D.graph(name, value, max)
        D.set('measure' .. name, 'Formula', string.format('%.3f', value or 0))
        if max then D.set('measure' .. name, 'MaxValue', string.format('%.3f', max)) end
    end

    -- pattern = format string or function
    function D.format(pattern, value)
        if not value then return '-' end
        return type(pattern) == 'function' and pattern(value) or string.format(pattern, value)
    end

    function D.bytes(value)
        for _, unit in ipairs({ { 1024 ^ 4, '%.2f TB' }, { 1024 ^ 3, '%.1f GB' }, { 1024 ^ 2, '%.0f MB' } }) do
            if value >= unit[1] then return string.format(unit[2], value / unit[1]) end
        end
        return string.format('%.0f KB', math.ceil(value / 1024))
    end

    function D.rate(value)
        if value >= 1000 * 1024 ^ 2 then return string.format('%.2f GB/s', value / 1024 ^ 3) end
        if value >= 100 * 1024 ^ 2 then return string.format('%.0f MB/s', value / 1024 ^ 2) end
        if value >= 1024 ^ 2 then return string.format('%.1f MB/s', value / 1024 ^ 2) end
        return string.format('%.0f KB/s', math.ceil(value / 1024))
    end

    function D.bits(value)
        if value >= 1e9 then return string.format('%.1f Gbit/s', value / 1e9) end
        if value >= 1e6 then return string.format('%.1f Mbit/s', value / 1e6) end
        return string.format('%.0f kbit/s', value / 1e3)
    end

    function D.level(value, yellow, red, normal)
        if value and value >= tonumber(red) then return D.var('RedColor') end
        if value and value >= tonumber(yellow) then return D.var('YellowColor') end
        return normal or D.var('textColor')
    end

    ---------------------------------------------------------------- Lowest and highest values

    function D.track(name, value)
        if not value or updates <= SKIP then return end
        local r = range[name]
        if not r then
            r = { min = value, max = value, maxTime = os.time() }
            range[name] = r
        end
        if value < r.min then r.min = value end
        if value > r.max then r.max, r.maxTime = value, os.time() end
    end

    function D.max(name) return range[name] and range[name].max end

    function D.maxText(name, pattern)
        local r = range[name]
        return r and D.format(pattern, r.max) .. os.date(' (%H:%M)', r.maxTime) or ''
    end

    function D.highest(name, pattern) return range[name] and 'max ' .. D.maxText(name, pattern) or '' end

    function D.rangeText(name, pattern, withTime)
        local r = range[name]
        if not r then return '' end
        return D.format(pattern, r.min) .. ' - ' .. (withTime and D.maxText(name, pattern) or D.format(pattern, r.max))
    end

    -- Table rows: { key, function that returns the value, pattern, pattern of the range or nil for no range }
    -- They use the meters <key>Now and <key>Range.
    function D.rows(list)
        for _, row in ipairs(list) do rows[#rows + 1] = row end
    end

    -- Program lists: measure<key>1 to n with the meters <key>1Value to n
    function D.programs(key, count, pattern)
        for i = 1, count do
            local value = D.value(key .. i)
            D.set(key .. i .. 'Value', 'Text', value > 0 and D.format(pattern, value) or '')
        end
    end

    ---------------------------------------------------------------- LibreHardwareMonitor

    -- Calls use(id, name, sensors) for all hardware whose id matches the pattern, sensors = list of { name, value, id }
    -- Rates are in bytes per second, sizes in MB and temperatures in degrees Celsius, whatever unit LibreHardwareMonitor uses.
    function D.hardware(pattern, use)
        local data = SKIN:GetMeasure('measureLHMData'):GetStringValue()
        local position = 1
        while true do
            local first, last, id = data:find('"HardwareId":"([^"]+)"', position)
            if not first then break end
            position = last
            if id:find(pattern) then
                local name = data:sub(math.max(1, first - 300), first):match('.*"Text":"([^"]*)"') or ''
                local stop = data:find('"HardwareId"', last, true) or #data
                local sensors = {}
                for text, content, sensor in data:sub(last, stop):gmatch('"Text":"([^"]*)","Min":"[^"]*","Value":"([^"]*)","Max":"[^"]*","SensorId":"([^"]+)"') do
                    local value = tonumber((content:gsub(',', '.'):match('^-?[%d.]+')))
                    if value then
                        local rate = ({ K = 1024, M = 1024 ^ 2, G = 1024 ^ 3 })[content:match('(%a)B/s$') or '']
                        local size = ({ [' '] = 1 / 1024 ^ 2, K = 1 / 1024, G = 1024, T = 1024 ^ 2 })[content:match('([ %a])B$') or '']
                        if sensor:find('/temperature/') and content:find('F$') then value = (value - 32) / 1.8 end
                        sensors[#sensors + 1] = { name = text, value = value * (rate or size or 1), id = sensor }
                    end
                end
                use(id, (name:gsub('%s+$', '')), sensors)
            end
        end
    end

    ---------------------------------------------------------------- Window

    -- The zoom can also be changed with the mouse or the menu of Rainmeter. True if it is another one than before.
    local function readZoom()
        local before = zoom
        zoom = tonumber(SKIN:ReplaceVariables('[$SkinZoomFactor]')) or zoom
        return math.abs(zoom - before) > 0.001
    end

    -- Work area of the monitor the skin is on, or the window if it is pinned
    local function workArea()
        local x, y = anchor and anchor.x + anchor.width / 2 or 0, anchor and anchor.y + 1 or 0
        if D.pinned then x, y = SKIN:GetX() + width * zoom / 2, SKIN:GetY() + height * zoom / 2 end
        for i = 1, 16 do
            local function area(name) return tonumber(D.var(name .. '@' .. i)) end
            local left = area('SCREENAREAX')
            if not left then break end
            local top = area('SCREENAREAY')
            if x >= left and x < left + area('SCREENAREAWIDTH') and y >= top and y < top + area('SCREENAREAHEIGHT') then
                return area('WORKAREAX'), area('WORKAREAY'), area('WORKAREAWIDTH'), area('WORKAREAHEIGHT')
            end
        end
        return tonumber(D.var('PWORKAREAX')), tonumber(D.var('PWORKAREAY')), tonumber(D.var('PWORKAREAWIDTH')), tonumber(D.var('PWORKAREAHEIGHT'))
    end

    -- The window never gets larger than the screen
    local function largest()
        local _, _, w, h = workArea()
        return math.max(MIN_ZOOM, math.floor(math.min(w / width, h / height) * 10) / 10)
    end

    local function move(x, y) SKIN:Bang('!Move', string.format('%.0f', x), string.format('%.0f', y)) end

    -- To the right of the skin or, if there is no room, to the left.
    -- A pinned window stays where it is, but never sticks out of the screen after zooming.
    local function place()
        if not anchor then return end
        local left, top, w, h = workArea()
        local ownWidth, ownHeight = width * zoom, height * zoom
        if D.pinned then
            return move(math.max(left, math.min(SKIN:GetX(), left + w - ownWidth)), math.max(top, math.min(SKIN:GetY(), top + h - ownHeight)))
        end
        local x = anchor.x + anchor.width + GAP
        if x + ownWidth > left + w then x = anchor.x - GAP - ownWidth end
        if x < left then x = left + w - ownWidth end
        local y = math.max(top, math.min(anchor.y, top + h - ownHeight))
        move(x, y)
    end

    local function resize()
        SKIN:Bang('!SetVariable', 'BackgroundHeight', string.format('%.0f', height))
        SKIN:Bang('!UpdateMeter', 'Background')
        SKIN:Bang('!UpdateMeterGroup', 'BackgroundLines')
        SKIN:Bang('!ShowMeter', 'Background')     -- makes Rainmeter check the window size
    end

    local function write()
        for _, row in ipairs(rows) do
            D.set(row[1] .. 'Now', 'Text', D.format(row[3], row[2]()))
            if row[4] then D.set(row[1] .. 'Range', 'Text', D.rangeText(row[1], row[4])) end
        end
        D.show()
        D.set('Footer', 'Text', string.format('Graphs: last %.0f minutes. Lowest and highest values since %s. %s, mouse wheel to zoom (%.0f%%).',
            tonumber(SKIN:GetVariable('DetailsGraphWidth', '300')) * tonumber(D.var('SkinUpdate')) / 60000, since,
            D.pinned and 'Drag to move' or 'Click to close', zoom * 100))
    end

    local function refresh()
        write()
        if D.graphs then D.graphs.refresh() end
        SKIN:Bang('!UpdateMeterGroup', 'Text')
        SKIN:Bang('!Redraw')
    end

    -- For windows whose height depends on their content
    function D.setHeight(value)
        if value ~= height then
            height = value
            resize()
        end
    end

    -- A pinned window stays open when something else is clicked
    function D.pin(on)
        if on == D.pinned then return end
        D.pinned = on
        D.set('PinIcon', 'Text', on and '[\\xE842]' or '[\\xE840]')
        D.set('PinIcon', 'FontColor', D.var(on and 'textColor' or 'textColorDark'))
        SKIN:Bang('!Draggable', on and '1' or '0')
        refresh()
    end

    -- $MouseX$ and $MouseY$ are positions without zoom
    function D.click(x, y)
        local right, top = width - x, y
        if top < BUTTONS and right >= CLOSE and right < PIN then return D.pin(not D.pinned) end
        if not D.pinned or top < BUTTONS and right < CLOSE then D.close() end
    end

    function D.focus(on) focused = on end

    -- The skin or this window has lost the focus. Closes the window, unless it was clicked itself or is pinned.
    function D.unfocus()
        if D.visible and not D.pinned and not focused then
            D.close()
            lost = os.clock()
        end
    end

    function D.toggle(x, y, w)
        if D.visible then return D.close() end
        -- The click on the info button has just taken the focus and closed the window
        if lost and os.clock() - lost < 0.5 then lost = nil return end
        anchor = { x = x, y = y, width = w }
        D.visible = true
        readZoom()
        if not limited or math.abs(zoom - limited) > 0.001 then preferred = zoom end
        limited = math.min(preferred, largest())
        if math.abs(zoom - limited) > 0.001 then
            zoom = limited
            SKIN:Bang('!SetZoomFactor', tostring(zoom))
        end
        refresh()
        place()
        steps = 0
        SKIN:Bang('!ShowFade')
    end

    function D.close()
        if D.visible then
            D.visible = false
            SKIN:Bang('!HideFade')
            D.pin(false)
        end
    end

    -- One step of the mouse wheel
    function D.zoom(step)
        if steps == 0 then
            readZoom()
            wanted = zoom
        end
        steps = steps + 1
        wanted = math.max(MIN_ZOOM, math.min(largest(), (math.floor(wanted * 10 + 0.5) + step) / 10))
    end

    -- Called shortly after every step, only the last one changes the size. The zoom is the same for all details windows.
    -- Rainmeter changes it without a refresh, so that graphs and highest values are kept.
    function D.zoomDone()
        steps = steps - 1
        if steps > 0 or math.abs(wanted - zoom) < 0.001 or not D.visible then return end
        zoom, limited = wanted, nil
        SKIN:Bang('!Skin:SetZoomFactor', 'Group=FrostDetails', tostring(zoom))
        refresh()
        place()
    end

    function D.update()
        updates = updates + 1
        if D.graphs then D.graphs.sample() end
        for _, row in ipairs(rows) do
            if row[4] then D.track(row[1], row[2]()) end
        end
        if D.visible then
            if readZoom() and D.pinned then place() end
            write()
            if D.graphs then D.graphs.draw() end
        end
        return D.visible and 1 or 0
    end

    return D
end

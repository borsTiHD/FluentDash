-- History graphs of all skins and details windows, drawn with Shape meters.
--
-- G = dofile(SKIN:GetVariable('@') .. 'Graph\\Graph.lua')(SKIN, 'UsedGraph | Core<1-32>Graph')
-- G.sample() stores the current values, G.draw() draws them. Skins do that with Skin.lua, details windows with Details.lua.
--
-- A graph is a meter with Meter=Shape, W, H and these options (also in its style):
--   Graph       = measure, or two separated by |. Their MinValue and MaxValue are the range.
--   GraphScale  = Auto: the highest visible value is the top (for rates without a fixed range)
--   GraphLimits = yellow | red: color of the current value like the rings, instead of GraphColor1
--   GraphColor  = 2: the first measure gets the second color
-- Graphs that are lower than 24 pixels are behind a text and get a calmer look.
--
-- The look is GraphStyle in Variables.inc, the colors are GraphColor1 and GraphColor2. The High colors are the ones of high values.

-- step = pixels per point, smooth = curves instead of straight lines, fill = opacity of the area at the top,
-- glow = opacity of the light around the line, bars = columns for the first measure
local STYLES = {
    Area    = { step = 4, smooth = true, width = 1.75, fill = 120, glow = 34, dot = true, grid = true, radius = 5 },
    Line    = { step = 4, smooth = true, width = 2, fill = 0, glow = 60, dot = true, grid = true, radius = 5 },
    Bars    = { step = 6, smooth = true, width = 1.75, fill = 0, glow = 0, grid = true, radius = 5, bars = true },
    Classic = { step = 1, width = 1, fill = 0, glow = 0, radius = 0 },
}
local TILE = 24                -- graphs that are lower are tiles
local SKIP = 2                 -- the first values after the start are not valid yet
local SPIKE = 0.12             -- share of the range from which on a short peak is shown in full, although a point is an average
local GRID = '255,255,255,14'
local NONE = 'Rectangle 0,0,0,0 | StrokeWidth 0 | Fill Color 0,0,0,0'

return function(SKIN, list)
    local G = {}
    local graphs, byName, shown = {}, {}, {}
    local count = 0            -- values that were stored so far, the history uses it as its index
    local style, colors

    local function set(section, option, value)
        local key = section .. '|' .. option
        if shown[key] ~= value then
            shown[key] = value
            SKIN:Bang('!SetOption', section, option, value)
        end
    end

    ---------------------------------------------------------------- Colors

    local function rgb(text)
        text = SKIN:ReplaceVariables(text or '')
        local r, g, b = text:match('^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)')
        if not r then
            r, g, b = text:match('^%s*(%x%x)(%x%x)(%x%x)')
            r, g, b = tonumber(r or 'ff', 16), tonumber(g or 'ff', 16), tonumber(b or 'ff', 16)
        end
        return { tonumber(r), tonumber(g), tonumber(b) }
    end

    -- Color between low and high, share = 0 to 1
    local function mix(pair, share, alpha)
        local c = {}
        for i = 1, 3 do c[i] = pair[1][i] + (pair[2][i] - pair[1][i]) * math.max(0, math.min(1, share)) end
        return string.format('%.0f,%.0f,%.0f,%.0f', c[1], c[2], c[3], alpha or 255)
    end

    -- list = GraphColor1, GraphColor1High, GraphColor2, GraphColor2High
    function G.colors(list) colors = { { rgb(list[1]), rgb(list[2]) }, { rgb(list[3]), rgb(list[4]) } } end

    local function level(value, limits)
        local yellow, red = limits:match('^%s*([%d.]+)%s*|%s*([%d.]+)')
        local name = value >= tonumber(red or 1e9) and 'RedColor' or value >= tonumber(yellow or 1e9) and 'YellowColor' or 'GreenColor'
        local color = rgb('#' .. name .. '#')
        return { color, color }
    end

    ---------------------------------------------------------------- Points

    -- One point for several values: their average, but short peaks and drops keep their height
    local function average(history, from, to, range)
        local sum, lowest, highest = 0, history[from], history[from]
        for i = from, to do
            sum = sum + history[i]
            lowest, highest = math.min(lowest, history[i]), math.max(highest, history[i])
        end
        local result = sum / (to - from + 1)
        if highest - result > SPIKE * range and highest - result >= result - lowest then return highest end
        if result - lowest > SPIKE * range then return lowest end
        return result
    end

    -- Points from left to right as { x, share of the height }. A point always has the same values, so that the curve moves without
    -- changing its shape. The last point is the current value.
    local function points(history, first, right, step, low, high)
        local result = {}
        local function add(index, value)
            result[#result + 1] = { right - (count - index), math.max(0, math.min(1, (value - low) / math.max(high - low, 1e-9))) }
        end
        local group = math.max(math.floor((count - right) / step), math.floor((first - 1) / step))
        while (group + 1) * step < count do
            add(group * step + (step + 1) / 2, average(history, math.max(first, group * step + 1), (group + 1) * step, high - low))
            group = group + 1
        end
        add(count, history[count])
        -- Begins exactly at the left edge
        while #result > 1 and result[2][1] <= 0 do table.remove(result, 1) end
        local a, b = result[1], result[2]
        if b and a[1] < 0 then
            a[2] = a[2] + (b[2] - a[2]) * -a[1] / (b[1] - a[1])
            a[1] = 0
        end
        return result
    end

    -- Path through the points. The curve is monotone: it never goes above or below the values next to it.
    local function path(p, smooth)
        local out = { string.format('%.1f,%.1f', p[1].x, p[1].y) }
        local slope, m = {}, {}
        for i = 1, #p - 1 do slope[i] = (p[i + 1].y - p[i].y) / math.max(p[i + 1].x - p[i].x, 0.01) end
        for i = 1, #p do
            local a, b = slope[i - 1] or slope[i], slope[i] or slope[i - 1]
            m[i] = not a and 0 or a * b <= 0 and 0 or 2 * a * b / (a + b)
        end
        for i = 2, #p do
            local a, b = p[i - 1], p[i]
            local third = (b.x - a.x) / 3
            out[i] = smooth and string.format('CurveTo %.1f,%.1f,%.1f,%.1f,%.1f,%.1f', b.x, b.y, a.x + third, a.y + m[i - 1] * third, b.x - third, b.y - m[i] * third)
                or string.format('LineTo %.1f,%.1f', b.x, b.y)
        end
        return table.concat(out, ' | ')
    end

    -- All columns in one path, the ways between them are on the lower edge and have no area
    local function columns(history, first, right, step, low, high, top, bottom, w)
        local out = { string.format('0,%.1f', bottom) }
        local highest, last = 0, math.floor((count - 1) / step)
        for group = math.max(math.floor((first - 1) / step), last - math.floor(w / step) + 1), last do
            local value = average(history, math.max(first, group * step + 1), math.min(count, (group + 1) * step), high - low)
            local share = math.max(0, math.min(1, (value - low) / math.max(high - low, 1e-9)))
            highest = math.max(highest, share)
            -- The columns stay in their place until the next one begins
            local x, y = w - (last - group + 1) * step + 1, bottom - math.max(1, share * (bottom - top))
            local r = math.min(1.5, bottom - y)
            local x2 = x + step - 2
            out[#out + 1] = string.format('LineTo %.1f,%.1f | LineTo %.1f,%.1f | CurveTo %.1f,%.1f,%.1f,%.1f | LineTo %.1f,%.1f | CurveTo %.1f,%.1f,%.1f,%.1f | LineTo %.1f,%.1f',
                x, bottom, x, y + r, x + r, y, x, y, x2 - r, y, x2, y + r, x2, y, x2, bottom)
        end
        out[#out + 1] = 'ClosePath 1'
        return table.concat(out, ' | '), highest
    end

    ---------------------------------------------------------------- Drawing

    local function range(graph)
        if not graph.auto then return end
        local high = 0
        for i, history in ipairs(graph.history) do
            if not graph.off[i] then
                for n = math.max(graph.first, count - graph.w), count do high = math.max(high, history[n] or 0) end
            end
        end
        return 0, math.max(high * 1.1, 1)
    end

    local function draw(graph)
        local meter = graph.meter
        local w, h = meter:GetW(), meter:GetH()
        -- Hidden parts of a skin are moved to the top, see Stack.lua
        if w < 8 or h < 4 or meter:GetY() == 0 then return end
        graph.w = w
        local name, tile = graph.name, h < TILE
        local shapes = {}
        local function shape(text) shapes[#shapes + 1] = text end

        shape(string.format('Rectangle 0,0,%d,%d,%d | Fill Color #barBGColor# | StrokeWidth 0', w, h, tile and math.min(style.radius, 3) or style.radius))
        if style.grid and not tile then
            for i = 1, 3 do shape(string.format('Rectangle 0,%.0f,%d,1 | Fill Color %s | StrokeWidth 0', h * i / 4, w, GRID)) end
        end

        local autoLow, autoHigh = range(graph)
        local top, base = tile and 1 or 3, tile and h or h - 1.5
        local right = (style.dot and not tile) and w - 5 or w

        -- The first measure is drawn last, so it is in front
        for n = count >= graph.first and #graph.measures or 0, 1, -1 do
            local history, measure = graph.history[n], graph.measures[n]
            if not graph.off[n] then
                local low, high = autoLow or measure:GetMinValue(), autoHigh or measure:GetMaxValue()
                local pair = graph.limits and level(history[count], graph.limits) or colors[n == 1 and graph.color or 3 - graph.color]
                local id = 'Graph' .. n
                local bottom = style.bars and n == 1 and h or base
                if n == 1 and (style.bars or tile and not style.smooth) then
                    local step = style.bars and (tile and 4 or style.step) or 1
                    local value, highest
                    if step > 1 then value, highest = columns(history, graph.first, right, step, low, high, top, bottom, w)
                    else
                        local p = points(history, graph.first, right, 1, low, high)
                        highest = 0
                        for _, q in ipairs(p) do
                            q.x, q.y = q[1], bottom - q[2] * (bottom - top)
                            highest = math.max(highest, q[2])
                        end
                        value = path(p) .. string.format(' | LineTo %.1f,%.1f | LineTo %.1f,%.1f | ClosePath 1', p[#p].x, bottom, p[1].x, bottom)
                    end
                    set(name, id .. 'Path', value)
                    set(name, id .. 'Fill', string.format('270 | %s ; 0.0 | %s ; 1.0', mix(pair, highest, tile and 90 or 235), mix(pair, 0, tile and 45 or 150)))
                    shape('Path ' .. id .. 'Path | Fill LinearGradient ' .. id .. 'Fill | StrokeWidth 0')
                else
                    local p = points(history, graph.first, right, style.step, low, high)
                    local highest, lowest = 0, 1
                    for _, q in ipairs(p) do
                        q.x, q.y = q[1], bottom - q[2] * (bottom - top)
                        highest, lowest = math.max(highest, q[2]), math.min(lowest, q[2])
                    end
                    local line = path(p, style.smooth)
                    local fill = tile and 105 or n == 1 and style.fill or style.fill * 0.6
                    if fill > 0 and #p > 1 then
                        set(name, id .. 'Path', line .. string.format(' | LineTo %.1f,%.1f | LineTo %.1f,%.1f | ClosePath 1', p[#p].x, h, p[1].x, h))
                        set(name, id .. 'Fill', string.format('270 | %s ; 0.0 | %s ; 1.0', mix(pair, highest, fill * (0.45 + 0.55 * highest)), mix(pair, 0, tile and 25 or 6)))
                        shape('Path ' .. id .. 'Path | Fill LinearGradient ' .. id .. 'Fill | StrokeWidth 0')
                    end
                    if #p > 1 then
                        -- A gradient needs a height, a flat line has one color
                        local stroke = 'Stroke Color ' .. mix(pair, p[#p][2])
                        if (highest - lowest) * h > 2 then
                            set(name, id .. 'Stroke', string.format('270 | %s ; 0.0 | %s ; 1.0', mix(pair, highest, tile and 80 or 255), mix(pair, lowest, tile and 80 or 255)))
                            stroke = 'Stroke LinearGradient ' .. id .. 'Stroke'
                        elseif tile then stroke = 'Stroke Color ' .. mix(pair, p[#p][2], 80) end
                        set(name, id .. 'Line', line .. ' | ClosePath 0')
                        local open = 'Path ' .. id .. 'Line | Fill Color 0,0,0,0 | StrokeStartCap Round | StrokeEndCap Round | StrokeLineJoin Round | '
                        if style.glow > 0 and not tile then
                            shape(open .. 'StrokeWidth 5 | Stroke Color ' .. mix(pair, (highest + lowest) / 2, n == 1 and style.glow or style.glow * 0.6))
                        end
                        shape(open .. string.format('StrokeWidth %.2f | ', tile and 1 or style.width) .. stroke)
                    end
                    if style.dot and not tile then
                        local last = p[#p]
                        shape(string.format('Ellipse %.1f,%.1f,4.5 | Fill Color %s | StrokeWidth 0', last.x, last.y, mix(pair, last[2], 70)))
                        shape(string.format('Ellipse %.1f,%.1f,2.25 | Fill Color %s | StrokeWidth 0', last.x, last.y, mix(pair, last[2])))
                    end
                end
            end
        end

        for i = 1, math.max(#shapes, graph.shapes) do set(name, i == 1 and 'Shape' or 'Shape' .. i, shapes[i] or NONE) end
        graph.shapes = math.max(#shapes, graph.shapes)
    end

    function G.draw() for _, graph in ipairs(graphs) do draw(graph) end end

    -- Draws now, without waiting for the next update of the skin
    function G.refresh()
        G.draw()
        for _, graph in ipairs(graphs) do SKIN:Bang('!UpdateMeter', graph.name) end
    end

    -- Called by the settings window. Without a refresh, so the history is kept.
    function G.style(name)
        style = STYLES[name] or STYLES.Area
        G.refresh()
        SKIN:Bang('!Redraw')
    end

    ---------------------------------------------------------------- Values

    function G.sample()
        count = count + 1
        for _, graph in ipairs(graphs) do
            for i, measure in ipairs(graph.measures) do
                graph.history[i][count] = measure:GetValue()
                graph.history[i][count - graph.keep] = nil
            end
            graph.first = math.max(SKIP + 1, count - graph.keep + 1)
        end
    end

    -- Shows or hides one of the lines of a graph
    function G.line(name, number, on) if byName[name] then byName[name].off[number] = not on end end

    ---------------------------------------------------------------- Start

    local function add(name)
        local meter = SKIN:GetMeter(name)
        if not meter then return print('Graph: no meter ' .. name) end
        local graph = { name = name, meter = meter, measures = {}, history = {}, off = {}, shapes = 0, w = 0, keep = 400, first = SKIP + 1 }
        for measure in meter:GetOption('Graph'):gmatch('[^|%s]+') do
            local found = SKIN:GetMeasure(measure)
            if found then graph.measures[#graph.measures + 1], graph.history[#graph.history + 1] = found, {} else print('Graph: no measure ' .. measure) end
        end
        graph.auto = meter:GetOption('GraphScale') == 'Auto'
        graph.color = tonumber(meter:GetOption('GraphColor')) or 1
        local limits = SKIN:ReplaceVariables(meter:GetOption('GraphLimits'))
        graph.limits = limits ~= '' and limits or nil
        graphs[#graphs + 1], byName[name] = graph, graph
    end

    for item in list:gmatch('[^|%s]+') do
        local before, from, to, after = item:match('^(.-)<(%d+)%-(%d+)>(.-)$')
        if before then for i = from, to do add(before .. i .. after) end else add(item) end
    end
    local function var(name) return SKIN:GetVariable(name, '') end
    style = STYLES[var('GraphStyle')] or STYLES.Area
    G.colors({ var('GraphColor1'), var('GraphColor1High'), var('GraphColor2'), var('GraphColor2High') })
    return G
end

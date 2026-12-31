-- Helpers for all scripts: reads variables and measures, writes options, formats values, remembers the lowest and highest ones and
-- reads the sensors of LibreHardwareMonitor. Details.lua has all of them, too.
--
-- H = dofile(SKIN:GetVariable('@') .. 'Helpers.lua')(SKIN)

return function(SKIN)
    local H = {}

    local SKIP = 3                 -- the first values after the start are not valid yet

    local shown = {}               -- last value of every option
    local range, updates = {}, 0

    ---------------------------------------------------------------- Helpers

    function H.var(name) return SKIN:GetVariable(name, '') end
    function H.measure(name) return SKIN:GetMeasure('measure' .. name) end
    function H.value(name) return H.measure(name):GetValue() end

    -- Only sends changes
    function H.set(section, option, value)
        local key = section .. '|' .. option
        if value ~= nil then value = tostring(value) end
        if shown[key] ~= value then
            shown[key] = value
            SKIN:Bang('!SetOption', section, option, value)
        end
    end

    function H.graph(name, value, max)
        H.set('measure' .. name, 'Formula', string.format('%.3f', value or 0))
        if max then H.set('measure' .. name, 'MaxValue', string.format('%.3f', max)) end
    end

    -- pattern = format string or function
    function H.format(pattern, value)
        if not value then return '-' end
        return type(pattern) == 'function' and pattern(value) or string.format(pattern, value)
    end

    -- From 1000 GB in TB, so a number never has more than three digits before the point
    function H.bytes(value)
        local gb = value / 1024 ^ 3
        if gb >= 1000 then return string.format('%.2f TB', gb / 1024) end
        if gb >= 1 then return string.format(gb >= 100 and '%.0f GB' or '%.1f GB', gb) end
        if value >= 1024 ^ 2 then return string.format('%.0f MB', value / 1024 ^ 2) end
        return string.format('%.0f KB', math.ceil(value / 1024))
    end

    function H.rate(value)
        if value >= 1000 * 1024 ^ 2 then return string.format('%.2f GB/s', value / 1024 ^ 3) end
        if value >= 100 * 1024 ^ 2 then return string.format('%.0f MB/s', value / 1024 ^ 2) end
        if value >= 1024 ^ 2 then return string.format('%.1f MB/s', value / 1024 ^ 2) end
        return string.format('%.0f KB/s', math.ceil(value / 1024))
    end

    function H.bits(value)
        if value >= 1e9 then return string.format('%.1f Gbit/s', value / 1e9) end
        if value >= 1e6 then return string.format('%.1f Mbit/s', value / 1e6) end
        return string.format('%.0f kbit/s', value / 1e3)
    end

    function H.level(value, yellow, red, normal)
        if value and value >= tonumber(red) then return H.var('RedColor') end
        if value and value >= tonumber(yellow) then return H.var('YellowColor') end
        return normal or H.var('textColor')
    end

    ---------------------------------------------------------------- Lowest and highest values

    -- Has to be called once per update
    function H.count() updates = updates + 1 end

    function H.track(name, value)
        if not value or updates <= SKIP then return end
        local r = range[name]
        if not r then
            r = { min = value, max = value, maxTime = os.time() }
            range[name] = r
        end
        if value < r.min then r.min = value end
        if value > r.max then r.max, r.maxTime = value, os.time() end
    end

    function H.max(name) return range[name] and range[name].max end

    function H.maxText(name, pattern)
        local r = range[name]
        return r and H.format(pattern, r.max) .. os.date(' (%H:%M)', r.maxTime) or ''
    end

    function H.highest(name, pattern) return range[name] and 'max ' .. H.maxText(name, pattern) or '' end

    function H.rangeText(name, pattern, withTime)
        local r = range[name]
        if not r then return '' end
        return H.format(pattern, r.min) .. ' - ' .. (withTime and H.maxText(name, pattern) or H.format(pattern, r.max))
    end

    ---------------------------------------------------------------- LibreHardwareMonitor

    -- Calls use(id, name, sensors, icon) for all hardware whose id matches the pattern, sensors = list of { name, value, id }
    -- icon = kind of hardware, "hdd" for all drives. The skin needs the download of Sensors.inc.
    -- Rates are in bytes per second, sizes in MB and temperatures in degrees Celsius, whatever unit LibreHardwareMonitor uses.
    function H.hardware(pattern, use)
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
                use(id, (name:gsub('%s+$', '')), sensors, data:match('^","ImageURL":"images_icon/(%w+)%.png"', last))
            end
        end
    end

    ---------------------------------------------------------------- Rainmeter.ini

    -- Reads the settings of Rainmeter (UTF-16). Returns a function that returns the section of a config as text or nil if there is none.
    -- Nil if the file cannot be read.
    function H.rainmeterIni()
        local file = io.open(SKIN:GetVariable('SETTINGSPATH') .. 'Rainmeter.ini', 'rb')
        if not file then return nil end
        local text = file:read('*a'):gsub('%z', '')
        file:close()
        return function(config)
            local _, start = text:find('[' .. config .. ']', 1, true)
            return start and text:sub(start + 1, text:find('\n%[', start) or #text)
        end
    end

    return H
end

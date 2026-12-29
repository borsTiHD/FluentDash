-- Writes the values of data.json into the measures listed in the option Sensors, see Sensors.inc.
-- Every measure has the option SensorId. A sensor that does not exist has the value 0 and is named once in the log.

local sensors = {}             -- { name of the measure, id, value = last value, reported }

function Initialize()
    for name in SELF:GetOption('Sensors'):gmatch('[^|%s]+') do
        sensors[#sensors + 1] = { name = name, id = SKIN:GetMeasure(name):GetOption('SensorId') }
    end
end

-- Only sends changes
local function set(sensor, value)
    if sensor.value ~= value then
        sensor.value = value
        SKIN:Bang('!SetOption', sensor.name, 'Formula', value)
    end
end

-- data.json was downloaded. A sensor looks like this: ..."Value":"89,8 W","Max":"203,5 W","SensorId":"/intelcpu/0/power/0"...
function Read()
    -- The download may finish after LibreHardwareMonitor was closed
    if SKIN:GetMeasure('measureLHMProcess'):GetValue() < 1 then return end

    local data = SKIN:GetMeasure('measureLHMData'):GetStringValue()
    for _, sensor in ipairs(sensors) do
        local position = data:find('"SensorId":"' .. sensor.id .. '"', 1, true)
        local text = position and data:sub(math.max(1, position - 200), position):match('.*"Value":"([^"]*)"')
        set(sensor, text and text:gsub(',', '.'):match('^-?%d+%.?%d*') or '0')
        if not position and not sensor.reported then
            print('LibreHardwareMonitor has no sensor "' .. sensor.id .. '" (' .. sensor.name .. ')')
            sensor.reported = true
        end
    end
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    for _, sensor in ipairs(sensors) do set(sensor, '0') end
end

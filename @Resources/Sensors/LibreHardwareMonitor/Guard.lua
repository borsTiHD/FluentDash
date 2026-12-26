-- Enables the LibreMeter measures only while their sensor is available, see Guard.inc.

local sensors, enabled, reported = {}, {}, {}

function Initialize()
    for name in SELF:GetOption('Sensors'):gmatch('[^|%s]+') do
        sensors[#sensors + 1] = name
    end
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    for _, name in ipairs(sensors) do
        SKIN:GetMeasure(name):Disable()
        enabled[name] = false
    end
end

-- data.json was downloaded: enable the measures whose SensorId is listed in it
function Check()
    -- The download may finish after LibreHardwareMonitor was closed
    if SKIN:GetMeasure('MeasureLHMProcess'):GetValue() < 1 then
        return
    end

    local data = SKIN:GetMeasure('MeasureLHMData'):GetStringValue()
    local changed = false

    for _, name in ipairs(sensors) do
        local measure = SKIN:GetMeasure(name)
        local id = measure:GetOption('SensorId')
        local found = data:find('"SensorId":"' .. id .. '"', 1, true) ~= nil

        if found and not enabled[name] then
            measure:Enable()
            changed = true
        elseif not found then
            measure:Disable()
            if not reported[name] then
                print('LibreHardwareMonitor has no sensor "' .. id .. '" (' .. name .. ')')
                reported[name] = true
            end
        end
        enabled[name] = found
    end

    if changed then
        SKIN:Bang('!Update')
    end
end

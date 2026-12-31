-- Temperature of the RAM modules for RAMdash, see @Resources\Sensors\LibreHardwareMonitor\RAM.inc.
-- Everything else comes from Windows. This script only shows the hottest module.

local METERS = { 'RAMTempText', 'RAMTemp' }
local H
local text                     -- option Text of the meter RAMTemp

-- data.json was downloaded. The hottest module counts, without a sensor the line is hidden.
function ReadSensors()
    local hottest
    H.hardware('^/memory/dimm/%d+$', function(id, _, sensors)
        for _, s in ipairs(sensors) do
            if s.id == id .. '/temperature/0' then hottest = math.max(hottest or 0, s.value) end
        end
    end)
    H.graph('RAMTemp', hottest)
    H.set('RAMTemp', 'Text', text)
    for _, meter in ipairs(METERS) do SKIN:Bang(hottest and '!ShowMeter' or '!HideMeter', meter) end
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    H.graph('RAMTemp', 0)
    H.set('RAMTemp', 'Text', '-')
end

function Initialize()
    H = dofile(SKIN:GetVariable('@') .. 'Helpers.lua')(SKIN)
    text = SKIN:GetMeter('RAMTemp'):GetOption('Text')
end

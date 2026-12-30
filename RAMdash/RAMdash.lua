-- Temperature of the RAM modules for RAMdash, see @Resources\Sensors\LibreHardwareMonitor\RAM.inc.
-- Everything else comes from Windows. Details.lua is only used for its helpers.

local METERS = { 'RAMTempText', 'RAMTemp' }
local D
local text                     -- option Text of the meter RAMTemp

-- data.json was downloaded. The hottest module counts, without a sensor the line is hidden.
function ReadSensors()
    -- The download may finish after LibreHardwareMonitor was closed
    if D.value('LHMProcess') < 1 then return end
    local hottest
    D.hardware('^/memory/dimm/%d+$', function(id, _, sensors)
        for _, s in ipairs(sensors) do
            if s.id == id .. '/temperature/0' then hottest = math.max(hottest or 0, s.value) end
        end
    end)
    D.graph('RAMTemp', hottest)
    D.set('RAMTemp', 'Text', text)
    for _, meter in ipairs(METERS) do SKIN:Bang(hottest and '!ShowMeter' or '!HideMeter', meter) end
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline()
    D.graph('RAMTemp', 0)
    D.set('RAMTemp', 'Text', '-')
end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    text = SKIN:GetMeter('RAMTemp'):GetOption('Text')
end

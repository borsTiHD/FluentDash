-- Values for the details window of GPUdash. Everything that is not special to the GPU is in @Resources\Details\Details.lua.

local now = {}                 -- current sensor values
local GPU                      -- finds the sensors of LibreHardwareMonitor, see GPU.lua
local topPower = 100           -- upper edge of the power graph in watts, if the limit of the card is not known
local set, value, var

-- LibreHardwareMonitor: called when data.json was downloaded
function ReadSensors()
    -- The download may finish after LibreHardwareMonitor was closed
    if D.value('LHMProcess') < 1 then return end
    now = GPU.list()[1] or {}
    if now.name then set('Title', 'Text', GPU.title(now)) end
    if now.fans then now.fan1, now.fan2 = now.fans[1] and now.fans[1].rpm, now.fans[2] and now.fans[2].rpm end
end

function Offline()
    now = {}
end

local function show()
    local hotYellow, hotRed = var('GPUHotTempYellowStarts'), var('GPUHotTempRedStarts')
    set('LoadValue', 'Text', D.format('%.0f%%', now.usage))
    set('LoadValue2', 'Text', D.format('%.0f%%', now.engine3D))
    set('LoadRange', 'Text', D.highest('usage', '%.0f%%'))
    set('TempValue', 'Text', D.format('%.0f\176C', now.temp))
    set('TempValue', 'FontColor', D.level(now.temp, var('GPUTempYellowStarts'), var('GPUTempRedStarts')))
    set('TempValue2', 'Text', D.format('%.0f\176C', now.hotSpot))
    set('TempValue2', 'FontColor', D.level(now.hotSpot, hotYellow, hotRed))
    set('TempRange', 'Text', D.highest('hotSpot', '%.0f'))
    set('ClockValue', 'Text', D.format('%.0f MHz', now.clock))
    set('ClockRange', 'Text', D.rangeText('clock', '%.0f', true))
    set('PowerValue', 'Text', D.format('%.0f W', now.power))
    set('PowerRange', 'Text', D.rangeText('power', '%.0f', true))
    set('VideoRAMValue', 'Text', D.format('%.1f GB', now.vram and now.vram / 1024))
    set('VideoRAMValue2', 'Text', D.format('%.0f%%', now.vram and now.total and now.vram / now.total * 100))
    set('VideoRAMRange', 'Text', D.rangeText('vram', '%.1f', true))
    set('BusValue', 'Text', D.format(D.rate, now.receive))
    set('BusValue2', 'Text', D.format(D.rate, now.send))
    set('BusRange', 'Text', D.highest('receive', D.rate))
    set('VRAMHeatNow', 'FontColor', D.level(now.vramTemp, hotYellow, hotRed))
    D.programs('TopGPU', 8, '%.1f%%')
    D.programs('TopVRAM', 8, D.bytes)
end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    GPU = dofile(SKIN:GetVariable('@') .. 'Sensors\\LibreHardwareMonitor\\GPU.lua')(D)
    set, value, var, D.show = D.set, D.value, D.var, show
    local function row(key, name, pattern, range) return { key, function() return now[name] end, pattern, range } end
    D.rows({
        row('Use3D', 'engine3D', '%.0f%%', '%.0f'), row('UseCopy', 'copy', '%.0f%%', '%.0f'), row('UseDecode', 'decode', '%.0f%%', '%.0f'),
        row('UseEncode', 'encode', '%.0f%%', '%.0f'), row('UseController', 'controller', '%.0f%%', '%.0f'), row('SharedRAM', 'shared', '%.0f MB', '%.0f'),
        row('VRAMHeat', 'vramTemp', '%.0f\176C', '%.0f'), row('VRAMClock', 'vramClock', '%.0f MHz', '%.0f'), row('Voltage', 'voltage', '%.3f V', '%.3f'),
        row('Fan1', 'fan1', '%.0f rpm', '%.0f'), row('Fan2', 'fan2', '%.0f rpm', '%.0f'),
        row('PowerShare', 'powerShare', '%.0f%%', '%.0f')
    })
end

function Update()
    topPower = math.max(topPower, now.power or 0)
    for name, key in pairs({ GraphUsage = 'usage', Graph3D = 'engine3D', GraphTemp = 'temp', GraphHotSpot = 'hotSpot', GraphClock = 'clock',
                             GraphReceive = 'receive', GraphSend = 'send' }) do
        D.graph(name, now[key])
    end
    D.graph('GraphPower', now.power, now.powerLimit or topPower)
    D.graph('GraphVRAM', now.vram, now.total)
    for _, key in ipairs({ 'usage', 'hotSpot', 'clock', 'power', 'receive' }) do D.track(key, now[key]) end
    D.track('vram', now.vram and now.vram / 1024)
    return D.update()
end

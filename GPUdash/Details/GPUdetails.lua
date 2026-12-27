-- Values for the details window of GPUdash. Everything that is not special to the GPU is in @Resources\Details\Details.lua.

local now = {}                 -- current sensor values
local set, value, var

-- LibreHardwareMonitor: called when data.json was downloaded
function ReadSensors()
    local names = {            -- kind and name of the sensor -> value, the highest one if there are several
        ['load GPU Core'] = 'usage', ['load D3D 3D'] = 'engine3D', ['load D3D Copy'] = 'copy', ['load D3D Video Decode'] = 'decode',
        ['load D3D Video Encode'] = 'encode', ['load GPU Memory Controller'] = 'controller',
        ['temperature GPU Core'] = 'temp', ['temperature GPU Hot Spot'] = 'hotSpot', ['temperature GPU Memory Junction'] = 'vramTemp',
        ['clock GPU Core'] = 'clock', ['clock GPU Memory'] = 'vramClock', ['power GPU Package'] = 'power', ['voltage GPU Core Voltage'] = 'voltage',
        ['fan GPU Fan 1'] = 'fan1', ['fan GPU Fan 2'] = 'fan2', ['smalldata D3D Dedicated Memory Used'] = 'vram',
        ['smalldata D3D Shared Memory Used'] = 'shared', ['throughput GPU PCIe Rx'] = 'receive', ['throughput GPU PCIe Tx'] = 'send'
    }
    local new = {}
    local gpu = var('LHM-GPU0-Usage'):match('^(/[^/]+/%d+)/') or ''
    D.hardware('^' .. gpu:gsub('%-', '%%-') .. '$', function(_, _, sensors)
        for _, s in ipairs(sensors) do
            local key = names[s.id:match('/(%a+)/%d+$') .. ' ' .. s.name]
            if key then new[key] = math.max(new[key] or 0, s.value) end
        end
    end)
    now = new
end

function Offline()
    now = {}
end

-- HWiNFO: only the sensors that are set in Variables.inc, 0 = not available
local function readHWiNFO()
    local function get(name)
        local v = D.measure(name) and value(name) or 0
        return v > 0 and v or nil
    end
    now = { usage = get('GPUusage'), power = get('GPUpower'), vram = get('GPUVRAMusage'), temp = get('GPUTemp'), clock = get('GPUcoreClock'),
            vramClock = get('GPUmemoryClock'), voltage = get('GPUvoltage'), hotSpot = get('GPUHotSpotTemp'), vramTemp = get('GPUVRAMTemp'),
            engine3D = get('GPU3D'), controller = get('GPUMemCtrl'), fan1 = get('GPUfanRPM') }
end

local function show()
    local hotYellow, hotRed = var('GPUHotTempYellowStarts'), var('GPUHotTempRedStarts')
    local total = tonumber(var('GPU0-VRAMMemoryTotal'))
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
    set('VideoRAMValue2', 'Text', D.format('%.0f%%', now.vram and now.vram / total * 100))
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
    set, value, var, D.show = D.set, D.value, D.var, show
    local function row(key, name, pattern, range) return { key, function() return now[name] end, pattern, range } end
    D.rows({
        row('Use3D', 'engine3D', '%.0f%%', '%.0f'), row('UseCopy', 'copy', '%.0f%%', '%.0f'), row('UseDecode', 'decode', '%.0f%%', '%.0f'),
        row('UseEncode', 'encode', '%.0f%%', '%.0f'), row('UseController', 'controller', '%.0f%%', '%.0f'), row('SharedRAM', 'shared', '%.0f MB', '%.0f'),
        row('VRAMHeat', 'vramTemp', '%.0f\176C', '%.0f'), row('VRAMClock', 'vramClock', '%.0f MHz', '%.0f'), row('Voltage', 'voltage', '%.3f V', '%.3f'),
        row('Fan1', 'fan1', '%.0f rpm', '%.0f'), row('Fan2', 'fan2', '%.0f rpm', '%.0f'),
        { 'PowerShare', function() return now.power and now.power / tonumber(var('GPU0-PowerLimit')) * 100 end, '%.0f%%', '%.0f' }
    })
end

function Update()
    if not D.lhm then readHWiNFO() end
    for name, key in pairs({ GraphUsage = 'usage', Graph3D = 'engine3D', GraphTemp = 'temp', GraphHotSpot = 'hotSpot', GraphClock = 'clock',
                             GraphPower = 'power', GraphVRAM = 'vram', GraphReceive = 'receive', GraphSend = 'send' }) do
        D.graph(name, now[key])
    end
    for _, key in ipairs({ 'usage', 'hotSpot', 'clock', 'power', 'receive' }) do D.track(key, now[key]) end
    D.track('vram', now.vram and now.vram / 1024)
    return D.update()
end

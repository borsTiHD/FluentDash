-- Fills GPUdash with the values of LibreHardwareMonitor, see @Resources\Sensors\LibreHardwareMonitor\GPU.inc.
-- GPU.lua finds the graphics card and its sensors, Details.lua is only used for its helpers.

local TITLE_LENGTH = 26        -- characters that fit into the skin in every font

-- Measure -> value of GPU.lua and the meter with its text, which is "-" if there is no sensor
local MEASURES = {
    GPUusage = { 'usage', 'GPUload%' },
    GPU3D = { 'engine3D', 'Engine3D' },
    GPUVideo = { 'video', 'EngineVideo' },
    GPUMemCtrl = { 'controller', 'MemCtrl' },
    GPUTemp = { 'temp', 'GPUTemp' },
    GPUHotSpotTemp = { 'hotSpot', 'HotSpotTemp' },
    GPUVRAMTemp = { 'vramTemp', 'VRAMTemp' },
    GPUpower = { 'power', 'PowerSecond' },
    GPUpowerPct = { 'powerShare', 'Power' },
    GPUVRAMusage = { 'vram', 'VRAMSecond' },
    GPUfanSpeed = { 'fanSpeed', 'FanSpeed' },
    GPUfanRPM = { 'fanRPM', 'FanSpeedSecond' },
    GPUcoreClock = { 'clock', 'CoreClock' },
    GPUmemoryClock = { 'vramClock', 'MemoryClock' },
    GPUvoltage = { 'voltage', 'CoreClockSecond' },
}
local texts = {}               -- meter -> its option Text in GPUdash.ini
local D, GPU

local function text(meter, available)
    texts[meter] = texts[meter] or SKIN:GetMeter(meter):GetOption('Text')
    D.set(meter, 'Text', available and texts[meter] or '-')
end

local function show(gpu)
    local fan = gpu.fans and gpu.fans[1]
    if fan then gpu.fanRPM, gpu.fanSpeed = fan.rpm, fan.percent end
    for measure, entry in pairs(MEASURES) do
        local value = gpu[entry[1]]
        D.graph(measure, value)
        text(entry[2], value)
    end
    if gpu.total then D.set('getGPURAM', 'Formula', string.format('%.0f', gpu.total)) end
    text('VRAM', gpu.vram and gpu.total)
    if gpu.name then
        -- Long names need the space of the other words, the details window shows everything
        local title = GPU.title(gpu)
        if #title > TITLE_LENGTH then title = title:gsub(' VRAM$', ''):gsub(' memory$', '') end
        if #title > TITLE_LENGTH then title = title:gsub('^GPU: ', '') end
        D.set('GPUtitle', 'Text', title)
    end
end

-- data.json was downloaded
function ReadSensors()
    -- The download may finish after LibreHardwareMonitor was closed
    if D.value('LHMProcess') > 0 then show(GPU.list()[1] or {}) end
end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline() show({}) end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    GPU = dofile(SKIN:GetVariable('@') .. 'Sensors\\LibreHardwareMonitor\\GPU.lua')(D)
end

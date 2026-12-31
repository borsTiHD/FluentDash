-- Fills GPUdash with the values of LibreHardwareMonitor, see @Resources\Sensors\LibreHardwareMonitor\GPU.inc.
-- GPU.lua finds the graphics card and its sensors. The details window gets all of its values, too.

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
local current = {}             -- values of the graphics card that is shown
local H, GPU, send

local function publish() send(current) end

local function text(meter, available)
    texts[meter] = texts[meter] or SKIN:GetMeter(meter):GetOption('Text')
    H.set(meter, 'Text', available and texts[meter] or '-')
end

local function show(gpu)
    current = gpu
    local fan = gpu.fans and gpu.fans[1]
    if fan then gpu.fanRPM, gpu.fanSpeed = fan.rpm, fan.percent end
    for measure, entry in pairs(MEASURES) do
        local value = gpu[entry[1]]
        H.graph(measure, value)
        text(entry[2], value)
    end
    if gpu.total then H.set('getGPURAM', 'Formula', string.format('%.0f', gpu.total)) end
    text('VRAM', gpu.vram and gpu.total)
    if gpu.name then
        -- Long names need the space of the other words, the details window shows everything
        gpu.title = GPU.title(gpu)
        local title = gpu.title
        if #title > TITLE_LENGTH then title = title:gsub(' VRAM$', ''):gsub(' memory$', '') end
        if #title > TITLE_LENGTH then title = title:gsub('^GPU: ', '') end
        H.set('GPUtitle', 'Text', title)
    end
    publish()
end

-- data.json was downloaded
function ReadSensors() show(GPU.list()[1] or {}) end

-- LibreHardwareMonitor is not running or its web server is not reachable
function Offline() show({}) end

function Initialize()
    H = dofile(SKIN:GetVariable('@') .. 'Helpers.lua')(SKIN)
    GPU = dofile(SKIN:GetVariable('@') .. 'Sensors\\LibreHardwareMonitor\\GPU.lua')(H)
    send, Details = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'GPUdash\\Details', publish)
end

-- Finds the graphics cards in data.json of LibreHardwareMonitor and their sensors by name, for NVIDIA, AMD and Intel.
-- Used by GPUdash and COOLINGdash.
--
-- GPU = dofile(SKIN:GetVariable('@') .. 'Sensors\\LibreHardwareMonitor\\GPU.lua')(H)   H = Helpers.lua
-- GPU.list() = all graphics cards, the one that is shown first. A value without a sensor is nil:
--   id, name, fans = { name, rpm, percent }
--   usage, engine3D, copy, decode, encode, video, controller, powerShare = percent, temp, hotSpot, vramTemp = degrees
--   clock, vramClock = MHz, power, powerLimit = watts, voltage = V, receive, send = bytes per second
--   vram, total, shared = MB, integrated = it has no memory of its own, vram and total are the RAM it shares

return function(H)
    local GPU = {}
    local limits = {}              -- id -> { share, watts }, power limit calculated from the highest share of it so far

    -- Kind and name of the sensors, the first one that exists is used. If several have this name, the highest value counts.
    local SENSORS = {
        usage = { 'load GPU Core', 'load D3D 3D' },
        engine3D = { 'load D3D 3D' },
        copy = { 'load D3D Copy' },
        decode = { 'load D3D Video Decode' },
        encode = { 'load D3D Video Encode' },
        video = { 'load GPU Video Engine' },
        controller = { 'load GPU Memory Controller' },
        temp = { 'temperature GPU Core' },
        hotSpot = { 'temperature GPU Hot Spot' },
        vramTemp = { 'temperature GPU Memory Junction', 'temperature GPU Memory' },
        clock = { 'clock GPU Core' },
        vramClock = { 'clock GPU Memory' },
        power = { 'power GPU Package', 'power GPU Total', 'power GPU Power', 'power GPU PPT', 'power GPU Core' },
        powerShare = { 'load GPU Power', 'load GPU Board Power' },
        voltage = { 'voltage GPU Core Voltage', 'voltage GPU Core' },
        vram = { 'data D3D Dedicated Memory Used', 'data GPU Memory Used' },
        total = { 'data GPU Memory Total', 'data D3D Dedicated Memory Total' },
        shared = { 'data D3D Shared Memory Used' },
        sharedTotal = { 'data D3D Shared Memory Total' },
        receive = { 'throughput GPU PCIe Rx' },
        send = { 'throughput GPU PCIe Tx' },
    }

    local function read(id, name, sensors)
        local gpu, values, control = { id = id, name = name, fans = {} }, {}, {}
        for _, s in ipairs(sensors) do
            -- Newer versions of LibreHardwareMonitor call "smalldata" "data", some cards number their sensors ("GPU Hot Spot #1")
            local kind = s.id:match('/(%a+)/%d+$'):gsub('^smalldata$', 'data')
            local key = kind .. ' ' .. s.name:gsub('%s+#%d+$', '')
            values[key] = math.max(values[key] or s.value, s.value)
            if kind == 'control' then control[s.name] = s.value end
        end
        for key, names in pairs(SENSORS) do
            for _, sensor in ipairs(names) do gpu[key] = gpu[key] or values[sensor] end
        end
        for _, s in ipairs(sensors) do
            if s.id:find('/fan/%d+$') then gpu.fans[#gpu.fans + 1] = { name = s.name, rpm = s.value, percent = control[s.name] } end
        end

        gpu.integrated = id:find('integrated') ~= nil
        if gpu.integrated then gpu.vram, gpu.total = gpu.shared, gpu.sharedTotal end
        -- With this name AMD means the load of the memory controller, NVIDIA the used memory
        if id:find('^/gpu%-amd/') then gpu.controller = values['load GPU Memory'] end
        if not gpu.video and (gpu.decode or gpu.encode) then gpu.video = math.max(gpu.decode or 0, gpu.encode or 0) end
        -- Cards that cannot measure a temperature report 0
        for _, key in ipairs({ 'temp', 'hotSpot', 'vramTemp' }) do
            if gpu[key] and gpu[key] <= 0 then gpu[key] = nil end
        end
        return gpu
    end

    -- Only NVIDIA knows the share of the power limit, the limit itself is not a sensor
    local function addPower(gpu)
        local fixed = tonumber(H.var('GPU0-PowerLimit')) or 0
        if fixed > 0 then
            gpu.powerLimit = fixed
            gpu.powerShare = gpu.power and gpu.power / gpu.powerLimit * 100
        elseif gpu.power and gpu.powerShare and gpu.powerShare > 0 then
            local limit = limits[gpu.id]
            if not limit or gpu.powerShare > limit.share then
                limit = { share = gpu.powerShare, watts = math.floor(gpu.power / gpu.powerShare * 10 + 0.5) * 10 }
                limits[gpu.id] = limit
            end
            gpu.powerLimit = limit.watts
        end
    end

    -- The card with the name in GPUName comes first, otherwise the one with the most memory of its own
    function GPU.list()
        local list, wanted = {}, H.var('GPUName'):lower()
        H.hardware('^/gpu%-', function(id, name, sensors)
            local gpu = read(id, name, sensors)
            gpu.order = #list + 1
            gpu.rank = wanted ~= '' and name:lower():find(wanted, 1, true) and math.huge or gpu.integrated and -1 or gpu.total or 0
            list[#list + 1] = gpu
        end)
        table.sort(list, function(a, b)
            if a.rank ~= b.rank then return a.rank > b.rank end
            return a.order < b.order
        end)
        for _, gpu in ipairs(list) do gpu.order, gpu.rank = nil, nil end
        if list[1] then addPower(list[1]) end
        return list
    end

    -- "GPU: RTX 4080 | 16 GB VRAM"
    function GPU.title(gpu)
        local name = gpu.name:gsub('%(R%)', ''):gsub('%(TM%)', ''):gsub('^NVIDIA ', ''):gsub('^GeForce ', ''):gsub('^AMD Radeon ', '')
        local memory = gpu.integrated and ' | shared memory' or gpu.total and string.format(' | %.0f GB VRAM', gpu.total / 1024) or ''
        return 'GPU: ' .. name .. memory
    end

    return GPU
end

-- @Resources\Sensors\LibreHardwareMonitor\GPU.lua and the skin GPUdash
return function(T)
    local NVIDIA = { 'NVIDIA GeForce RTX 9090', '/gpu-nvidia/0', 'nvidia',
        { 'GPU Package', '/gpu-nvidia/0/power/0', '160,0 W' }, { 'GPU Core', '/gpu-nvidia/0/clock/0', '2500,0 MHz' },
        { 'GPU Core', '/gpu-nvidia/0/temperature/0', '60,0 C' }, { 'GPU Hot Spot', '/gpu-nvidia/0/temperature/2', '71,0 C' },
        { 'GPU Memory Junction', '/gpu-nvidia/0/temperature/3', '66,0 C' }, { 'GPU Core', '/gpu-nvidia/0/load/0', '97,0 %' },
        { 'GPU Memory Controller', '/gpu-nvidia/0/load/1', '40,0 %' }, { 'GPU Video Engine', '/gpu-nvidia/0/load/2', '5,0 %' },
        { 'GPU Memory', '/gpu-nvidia/0/load/3', '25,0 %' }, { 'GPU Power', '/gpu-nvidia/0/load/4', '50,0 %' },
        { 'D3D 3D', '/gpu-nvidia/0/load/7', '90,0 %' }, { 'D3D Copy', '/gpu-nvidia/0/load/8', '1,0 %' }, { 'D3D Copy', '/gpu-nvidia/0/load/9', '3,0 %' },
        { 'GPU Fan 1', '/gpu-nvidia/0/fan/1', '1200 RPM' }, { 'GPU Fan 2', '/gpu-nvidia/0/fan/2', '1100 RPM' },
        { 'GPU Fan 1', '/gpu-nvidia/0/control/1', '45,0 %' }, { 'GPU Fan 2', '/gpu-nvidia/0/control/2', '44,0 %' },
        { 'GPU Memory Total', '/gpu-nvidia/0/smalldata/2', '16384,0 MB' }, { 'D3D Dedicated Memory Used', '/gpu-nvidia/0/smalldata/3', '4096,0 MB' },
        { 'GPU PCIe Rx', '/gpu-nvidia/0/throughput/0', '2,0 MB/s' } }
    local AMD = { 'AMD Radeon RX 9999 XT', '/gpu-amd/1', 'ati',
        { 'GPU Core', '/gpu-amd/1/temperature/0', '55,0 C' }, { 'GPU Memory', '/gpu-amd/1/temperature/1', '70,0 C' },
        { 'GPU Hot Spot', '/gpu-amd/1/temperature/7', '80,0 C' }, { 'GPU Core', '/gpu-amd/1/load/0', '30,0 %' }, { 'GPU Memory', '/gpu-amd/1/load/1', '12,0 %' },
        { 'D3D Video Decode', '/gpu-amd/1/load/5', '8,0 %' }, { 'GPU Package', '/gpu-amd/1/power/3', '200,0 W' }, { 'GPU Core', '/gpu-amd/1/voltage/0', '1,000 V' },
        { 'GPU Fan', '/gpu-amd/1/fan/0', '900 RPM' }, { 'GPU Fan', '/gpu-amd/1/control/0', '30,0 %' },
        { 'GPU Memory Total', '/gpu-amd/1/data/2', '20,0 GB' }, { 'GPU Memory Used', '/gpu-amd/1/data/0', '2,5 GB' } }
    local INTEL = { 'Intel(R) UHD Graphics 999', '/gpu-intel-integrated/x', 'intel',
        { 'GPU Power', '/gpu-intel-integrated/x/power/0', '3,0 W' }, { 'D3D 3D', '/gpu-intel-integrated/x/load/7', '11,0 %' },
        { 'D3D Shared Memory Used', '/gpu-intel-integrated/x/smalldata/0', '512,0 MB' }, { 'D3D Shared Memory Total', '/gpu-intel-integrated/x/smalldata/2', '16384,0 MB' } }

    local function start(cards, variables)
        local skin = T.skin({ measures = { measureLHMData = { text = T.data.lhm(cards) } }, variables = variables })
        local _, helpers = T.load('@Resources\\Helpers.lua', skin)
        local _, graphics = T.load('@Resources\\Sensors\\LibreHardwareMonitor\\GPU.lua', skin)
        return graphics(helpers(skin))
    end

    T.test('GPU: NVIDIA', function()
        local G = start({ NVIDIA })
        local gpu = G.list()[1]
        for key, value in pairs({ usage = 97, engine3D = 90, copy = 3, video = 5, controller = 40, temp = 60, hotSpot = 71, vramTemp = 66, clock = 2500,
            power = 160, powerShare = 50, powerLimit = 320, vram = 4096, total = 16384, receive = 2 * 1024 ^ 2 }) do T.equal(gpu[key], value, key) end
        T.equal(#gpu.fans, 2, 'Fans')
        T.equal(gpu.fans[2].rpm .. ' ' .. gpu.fans[2].percent, '1100 44', 'Second fan')
        T.equal(G.title(gpu), 'GPU: RTX 9090 | 16 GB VRAM', 'Title')
    end)

    T.test('GPU: AMD', function()
        local G = start({ AMD })
        local gpu = G.list()[1]
        for key, value in pairs({ usage = 30, controller = 12, video = 8, temp = 55, hotSpot = 80, vramTemp = 70, power = 200, voltage = 1,
            vram = 2560, total = 20480 }) do T.equal(gpu[key], value, key) end
        T.equal(gpu.powerShare, nil, 'Share of an unknown power limit')
        T.equal(gpu.fans[1].percent, 30, 'Fan')
        T.equal(G.title(gpu), 'GPU: RX 9999 XT | 20 GB VRAM', 'Title')
        T.equal(start({ AMD }, { ['GPU0-PowerLimit'] = 400 }).list()[1].powerShare, 50, 'Share of a limit that is set')
    end)

    T.test('GPU: integrated graphics', function()
        local G = start({ INTEL })
        local gpu = G.list()[1]
        for key, value in pairs({ usage = 11, power = 3, vram = 512, total = 16384 }) do T.equal(gpu[key], value, key) end
        T.equal(gpu.temp, nil, 'Temperature')
        T.equal(G.title(gpu), 'GPU: Intel UHD Graphics 999 | shared memory', 'Title')
    end)

    T.test('GPU: numbered sensors and cards without a hot spot', function()
        local gpu = start({ { 'NVIDIA X', '/gpu-nvidia/0', 'nvidia', { 'GPU Hot Spot #1', '/gpu-nvidia/0/temperature/4', '61,0 C' },
            { 'GPU Hot Spot #2', '/gpu-nvidia/0/temperature/5', '64,0 C' }, { 'GPU Memory Junction', '/gpu-nvidia/0/temperature/3', '0,0 C' } } }).list()[1]
        T.equal(gpu.hotSpot, 64, 'Hot spot')
        T.equal(gpu.vramTemp, nil, 'Memory without a sensor')
    end)

    T.test('GPU: several cards', function()
        local function first(variables) return start({ INTEL, NVIDIA, AMD }, variables).list()[1].name end
        T.equal(first(), AMD[1], 'The one with the most memory')
        T.equal(first({ GPUName = 'rtx 9090' }), NVIDIA[1], 'The one that is set')
        T.equal(first({ GPUName = 'missing' }), AMD[1], 'The one that is set does not exist')
        T.equal(#start({}).list(), 0, 'No card')
    end)

    T.test('GPUdash: values and texts', function()
        local measures = { measureLHMData = { text = T.data.lhm({ AMD }) } }
        local skin = T.skin({ measures = measures, meters = function(name) return { options = { Text = name .. ' %1' } } end })
        local script = T.load('GPUdash\\GPUdash.lua', skin)
        script.Initialize()
        script.ReadSensors()
        T.equal(skin.option('measureGPUTemp', 'Formula'), '55.000', 'Temperature')
        T.equal(skin.option('GPUTemp', 'Text'), 'GPUTemp %1', 'Text of the temperature')
        T.equal(skin.option('measureGPUfanRPM', 'Formula'), '900.000', 'Fan')
        T.equal(skin.option('Power', 'Text'), '-', 'Share of the unknown power limit')
        T.equal(skin.option('getGPURAM', 'Formula'), '20480', 'Memory')
        T.equal(skin.option('GPUtitle', 'Text'), 'GPU: RX 9999 XT | 20 GB', 'A long title without VRAM')
        script.Offline()
        T.equal(skin.option('GPUTemp', 'Text'), '-', 'Text without LibreHardwareMonitor')
        T.equal(skin.option('measureGPUTemp', 'Formula'), '0.000', 'Temperature without LibreHardwareMonitor')
    end)

    T.test('GPUdash: the details window gets all values', function()
        local measures = { measureLHMData = { text = T.data.lhm({ INTEL, NVIDIA }) } }
        local dash = T.skin({ measures = measures, meters = function(name) return { options = { Text = name } } end, variables = { GPUName = 'RTX 9090' } })
        local sender = T.load('GPUdash\\GPUdash.lua', dash)
        sender.Initialize()
        sender.ReadSensors()
        T.equal(table.concat(dash.bangs):find('Receive'), nil, 'Something was sent before the window was loaded')
        sender.Details(true)
        local skin = T.skin({ measures = function() return { value = 0 } end, variables = { SkinUpdate = 1000, DetailsWidth = 600, DetailsHeight = 400,
            GPUTempYellowStarts = 50, GPUTempRedStarts = 80, GPUHotTempYellowStarts = 90, GPUHotTempRedStarts = 100 } })
        local script = T.load('GPUdash\\Details\\GPUdetails.lua', skin)
        script.Initialize()
        T.receive(dash, script)
        script.D.show()
        T.equal(skin.option('Title', 'Text'), 'GPU: RTX 9090 | 16 GB VRAM', 'Title')
        T.equal(skin.option('TempValue', 'Text') .. ' ' .. skin.option('TempValue', 'FontColor'), '60\176C yellow', 'Temperature')
        T.equal(skin.option('PowerValue', 'Text'), '160 W', 'Power')
        sender.Offline()
        T.receive(dash, script)
        script.D.show()
        T.equal(skin.option('PowerValue', 'Text'), '-', 'Power without LibreHardwareMonitor')
    end)
end

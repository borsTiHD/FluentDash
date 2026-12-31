-- CPUdash\Cores.lua together with the helpers of Details.lua
return function(T)
    -- topology = output of Topology.ps1, sensors = data.json
    local function start(topology, threads, sensors)
        local measures = { measureCPUname = { text = 'Test CPU' }, measureTopology = { text = topology }, measureLHMData = { text = sensors or '' },
            measureLHMProcess = { value = 1 } }
        local skin = T.skin({ measures = measures, texts = { ['%NUMBER_OF_PROCESSORS%'] = tostring(threads) },
            variables = { PumpRpmFactor = 0.5, ['LHM-MOBO-PUMP-Fan'] = '/lpc/chip/0/fan/1', ['LHM-MOBO-SYS1-Fan'] = '/lpc/chip/0/fan/2' } })
        local _, details = T.load('@Resources\\Details\\Details.lua', skin)
        local D = details(skin)
        local _, cores = T.load('CPUdash\\Cores.lua', skin)
        local C = cores(skin, D)
        return C, skin, measures
    end

    local function names(C)
        local list = {}
        for i, core in ipairs(C.list) do list[i] = core.name end
        return table.concat(list, ' ')
    end

    -- E-cores first, as some CPUs count them
    local HYBRID = '0;0\n0;1\n1;2,3\n1;4,5\n'

    T.test('Cores: P- and E-cores', function()
        local C, skin = start(HYBRID, 6)
        C.update()
        C.readTopology()
        T.equal(names(C), 'P1 P2 E1 E2', 'Cores')
        T.equal(C.fast .. ' ' .. C.slow, '2 2', 'Number')
        T.equal(skin.option('measureCore1T1', 'Processor'), '3', 'First thread of P1')
        T.equal(skin.option('measureCore1T2', 'Processor'), '4', 'Second thread of P1')
        T.equal(skin.option('measureCore3T1', 'Processor'), '1', 'Thread of E1')
        T.equal(skin.enabled.measureCore3T2, false, 'Second thread of E1')
        T.equal(skin.enabled.measureCore5, false, 'Place 5')
    end)

    T.test('Cores: only one kind', function()
        local C = start('0;0,1\n0;2,3\n', 4)
        C.readTopology()
        T.equal(names(C), 'C1 C2', 'Cores')
        T.equal(C.fast .. ' ' .. C.slow, '2 0', 'Number')
    end)

    T.test('Cores: every thread is a core if PowerShell is blocked', function()
        local C, skin = start('', 3)
        C.readTopology()
        T.equal(names(C), 'C1 C2 C3', 'Cores')
        T.equal(#skin.log, 1, 'Messages in the log')
    end)

    T.test('Cores: more than 32', function()
        local lines = {}
        for i = 1, 40 do lines[i] = '0;' .. i - 1 end
        local C = start(table.concat(lines, '\n'), 40)
        C.readTopology()
        T.equal(#C.list, 32, 'Cores')
    end)

    T.test('Cores: the saved result is only used for the same CPU', function()
        start(HYBRID, 6).readTopology()
        local C, skin = start('', 6)
        C.update()
        T.equal(names(C), 'P1 P2 E1 E2', 'Same CPU')
        C, skin = start('', 8)
        C.update()
        T.equal(#C.list, 0, 'Cores after a change')
        T.equal(skin.bangs[#skin.bangs], '!CommandMeasure measureTopology Run', 'Last bang')
    end)

    T.test('Cores: sensors of Intel', function()
        local C = start(HYBRID, 6, T.data.lhm({
            { 'Board', '/lpc/chip/0', 'chip', { 'Pump', '/lpc/chip/0/fan/1', '4610 RPM' }, { 'Fan', '/lpc/chip/0/fan/2', '900 RPM' } },
            { 'Intel', '/intelcpu/0', 'cpu',
                { 'P-Core #2', '/intelcpu/0/clock/2', '5500,1 MHz' }, { 'E-Core #1', '/intelcpu/0/clock/3', '4300,0 MHz' },
                { 'P-Core #1', '/intelcpu/0/temperature/0', '61,5 C' }, { 'E-Core #3', '/intelcpu/0/temperature/9', '99,0 C' },
                { 'P-Core #1 Distance to TjMax', '/intelcpu/0/temperature/5', '38,5 C' }, { 'E-Core #1 Distance to TjMax', '/intelcpu/0/temperature/6', '44,0 C' },
                { 'CPU Package', '/intelcpu/0/temperature/8', '63,0 C' }, { 'CPU Package', '/intelcpu/0/power/0', '89,8 W' },
                { 'CPU Core', '/intelcpu/0/voltage/0', '1,250 V' } },
        }))
        C.readTopology()
        C.readSensors()
        T.equal(C.now.clock[2], 5500.1, 'Clock of P2')
        T.equal(C.now.clock[3], 4300, 'Clock of E1')
        T.equal(C.now.temp[1], 61.5, 'Temperature of P1')
        T.equal(C.highest('temp'), 61.5, 'Highest temperature')
        T.equal(C.now.temp[5], nil, 'Temperature of a core that does not exist')
        T.equal(C.now.margin, 38.5, 'Margin')
        T.equal(C.now.temperature, 63, 'Temperature')
        T.equal(C.now.power, 89.8, 'Power')
        T.equal(C.now.voltage, 1.25, 'Voltage')
        T.equal(C.now.pump, 2305, 'Pump')
        T.equal(C.now.fan, 900, 'Fan')
    end)

    T.test('Cores: sensors of AMD', function()
        local C, _, measures = start('0;0,1\n0;2,3\n', 4, T.data.lhm({
            { 'AMD', '/amdcpu/0', 'cpu', { 'Core #2', '/amdcpu/0/clock/2', '5050,0 MHz' }, { 'Core (Tctl/Tdie)', '/amdcpu/0/temperature/2', '55,3 C' },
                { 'Package', '/amdcpu/0/power/0', '70,0 W' }, { 'Core (SVI2 TFN)', '/amdcpu/0/voltage/2', '1,100 V' } },
        }))
        C.readTopology()
        C.readSensors()
        T.equal(C.now.clock[2], 5050, 'Clock of C2')
        T.equal(C.now.temp[1], nil, 'Temperature of C1')
        T.equal(C.now.temperature, 55.3, 'Temperature')
        T.equal(C.now.power, 70, 'Power')
        T.equal(C.now.voltage, 1.1, 'Voltage')
        C.offline()
        measures.measureLHMProcess.value = 0
        C.readSensors()
        T.equal(C.now.power, nil, 'Power after a late download')
    end)
end

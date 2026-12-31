-- @Resources\Sensors\LibreHardwareMonitor\Board.lua and COOLINGdash\Cooling.lua
return function(T)
    local LIMITS = { CPU = { 80, 95 }, GPU = { 80, 88 }, GPUHot = { 95, 105 }, RAM = { 55, 70 }, Board = { 75, 90 }, System = { 45, 55 }, SSD = { 60, 70 }, HDD = { 45, 55 } }

    local function variables(more)
        local list = { PumpRpmFactor = 1, FanMaxSpeed = 2000, PumpMaxSpeed = 3000 }
        for name, limit in pairs(LIMITS) do list[name .. 'TempYellowStarts'], list[name .. 'TempRedStarts'] = limit[1], limit[2] end
        for name, value in pairs(more or {}) do list[name] = value end
        return list
    end

    -- temps and fans = { name, value }, the number is the position
    local function chip(id, temps, fans, controls)
        local hardware = { 'Chip', id, 'chip' }
        for i, t in ipairs(temps) do hardware[#hardware + 1] = { t[1], id .. '/temperature/' .. i - 1, t[2] .. ',0 C' } end
        for i, f in ipairs(fans) do hardware[#hardware + 1] = { f[1], id .. '/fan/' .. i - 1, f[2] .. ' RPM' } end
        for i, c in ipairs(controls or {}) do hardware[#hardware + 1] = { 'Control', id .. '/control/' .. i - 1, c .. ',0 %' } end
        return hardware
    end

    local function board(name) return { name, '/motherboard', 'mainboard' } end

    local function startBoard(hardware, more)
        local skin = T.skin({ measures = { measureLHMData = { text = T.data.lhm(hardware) } }, variables = variables(more) })
        local _, details = T.load('@Resources\\Details\\Details.lua', skin)
        local _, create = T.load('@Resources\\Sensors\\LibreHardwareMonitor\\Board.lua', skin)
        return create(details(skin))
    end

    local function names(list)
        local result = {}
        for i, entry in ipairs(list) do result[i] = entry.name .. (entry.limits and '=' .. entry.limits or '') .. (entry.pump and '*' or '') end
        return table.concat(result, ', ')
    end

    local UNKNOWN = { { 'Temperature #1', 34 }, { 'Temperature #2', 46 }, { 'Temperature #3', 52 } }
    local FANS = { { 'Fan #1', 0 }, { 'Fan #2', 1000 }, { 'Fan #3', 0 }, { 'Fan #4', 0 }, { 'Fan #5', 4600 } }

    T.test('Board: names of LibreHardwareMonitor', function()
        local B = startBoard({ board('MSI B550-A PRO'), chip('/lpc/a/0',
            { { 'CPU Core', 70 }, { 'System', 50 }, { 'VRM MOS', 60 }, { 'Chipset', 55 }, { 'CPU Socket', 58 }, { 'System #1', 35 }, { 'AUXTIN', 90 }, { 'PCIe x1', 127 } },
            { { 'CPU Fan', 900 }, { 'Pump Fan', 2800 }, { 'System Fan #1', 700 }, { 'System Fan #5 / Pump', 600 } }) })
        local temps, fans = B.read()
        T.equal(names(temps), 'System=Board, VRM MOS=Board, Chipset=Board, System #1=System, AUXTIN', 'Temperatures')
        T.equal(names(fans), 'CPU Fan, Pump Fan*, SYS Fan #1, SYS Fan #5', 'Fans')
        local pump, fan = B.main(fans)
        T.equal(pump.name .. ', ' .. fan.name, 'Pump Fan, CPU Fan', 'Pump and most important fan')
    end)

    T.test('Board: numbered sensors', function()
        local temps, fans = startBoard({ board('Gigabyte Z790 AORUS ELITE AX'), chip('/lpc/a/0', UNKNOWN, FANS) }).read()
        T.equal(names(temps), 'System 1=System, Chipset=Board', 'Temperatures of a known board')
        T.equal(names(fans), 'CPU Fan, SYS Fan, SYS Fan 2, SYS Fan 3, Pump*', 'Fans of a known board')
        temps, fans = startBoard({ board('Other board'), chip('/lpc/a/0', UNKNOWN, FANS) }).read()
        T.equal(names(temps), 'Temperature #1, Temperature #2, Temperature #3', 'Temperatures of an unknown board')
        T.equal(names(fans), 'Fan #1, Fan #2, Fan #3, Fan #4, Fan #5', 'Fans of an unknown board')
    end)

    T.test('Board: names of the user', function()
        local temps, fans = startBoard({ board('Other board'), chip('/lpc/a/0', UNKNOWN, FANS) },
            { BoardTempNames = 'System 1 | - | CPU', BoardFanNames = 'Front||-' }).read()
        T.equal(names(temps), 'System 1=System, CPU=Board', 'Temperatures')
        T.equal(names(fans), 'Front, Fan #2, Fan #4, Fan #5', 'Fans')
    end)

    T.test('Board: pump and fan of the user', function()
        local B = startBoard({ board('Other board'), chip('/lpc/a/0', {}, FANS) }, { ['LHM-MOBO-PUMP-Fan'] = '/lpc/a/0/fan/4', ['LHM-MOBO-SYS1-Fan'] = '/lpc/a/0/fan/2' })
        local _, fans = B.read()
        local pump, fan = B.main(fans)
        T.equal(pump.name .. ' ' .. pump.rpm, 'Pump 4600', 'Pump')
        T.equal(fan.name .. ' ' .. fan.rpm, 'Fan #3 0', 'Fan')
        T.equal(tostring(pump.expected) .. ' ' .. tostring(fan.expected) .. ' ' .. tostring(fans[1].expected), 'true true false', 'Expected')
    end)

    T.test('Board: two chips', function()
        local temps, fans = startBoard({ board('Gigabyte Z790 AORUS ELITE AX'), chip('/lpc/a/0', UNKNOWN, FANS), chip('/lpc/b/0', UNKNOWN, FANS) }).read()
        local keys = {}
        for _, list in ipairs({ temps, fans }) do
            for _, entry in ipairs(list) do
                T.equal(keys[entry.key], nil, 'Key ' .. entry.key)
                keys[entry.key] = true
            end
            keys = {}
        end
        T.equal(temps[3].name .. ', ' .. fans[10].name, 'Temperature #1, Fan #5', 'Names of the second chip')
    end)

    T.test('Board: Fahrenheit', function()
        local temps = startBoard({ { 'Chip', '/lpc/a/0', 'chip', { 'Chipset', '/lpc/a/0/temperature/0', '122,0 F' } } }).read()
        T.equal(temps[1].value, 50, 'Temperature')
    end)

    -- updates = list of the hardware at every update
    local function startCooling(updates, more)
        local measures = { measureLHMData = {}, measureLHMProcess = { value = 1 }, measureLogName = {} }
        local skin = T.skin({ measures = measures, variables = variables(more) })
        local script = T.load('COOLINGdash\\Cooling.lua', skin)
        script.Initialize()
        for _, hardware in ipairs(updates) do
            measures.measureLHMData.text = T.data.lhm(hardware)
            script.ReadLHM()
            script.Update()
        end
        return skin, script, measures
    end

    local function places(skin)
        local result = {}
        for i = 1, 7 do result[i] = skin.visible['Area' .. i] and skin.option('Area' .. i, 'X') or '-' end
        return table.concat(result, ' ')
    end

    local CPU = { 'CPU', '/amdcpu/0', 'cpu', { 'Core (Tctl/Tdie)', '/amdcpu/0/temperature/2', '60,0 C' } }
    local GPU = { 'NVIDIA X', '/gpu-nvidia/0', 'nvidia', { 'GPU Core', '/gpu-nvidia/0/temperature/0', '50,0 C' },
        { 'GPU Fan', '/gpu-nvidia/0/fan/1', '0 RPM' }, { 'GPU Fan', '/gpu-nvidia/0/control/1', '0,0 %' } }

    T.test('Cooling: a warm CPU sensor of the mainboard is no problem', function()
        local hardware = { board('Other board'), chip('/lpc/a/0', { { 'CPU Core', 70 }, { 'Temperature #2', 95 }, { 'VRM MOS', 60 } }, { { 'CPU Fan', 900 } }), CPU }
        local skin = startCooling({ hardware, hardware, hardware, hardware })
        T.equal(skin.option('Title', 'Text'), 'COOLING: all fine', 'Title')
        T.equal(skin.option('Area7Value', 'Text'), '60\176', 'Mainboard')
    end)

    T.test('Cooling: only areas with a sensor have a circle', function()
        local skin, script, measures = startCooling({ { CPU, GPU } })
        T.equal(places(skin), '20 - 288 - - - -', 'CPU and GPU')
        script.Offline()
        script.Update()
        T.equal(places(skin), '20 - 288 - - - -', 'After LibreHardwareMonitor was closed')
        T.equal(skin.option('Area1Value', 'Text'), '-', 'CPU after LibreHardwareMonitor was closed')
        measures.measureLHMProcess.value = 0
        script.ReadLHM()
        script.Update()
        T.equal(skin.option('Area1Value', 'Text'), '-', 'CPU after a late download')
        T.equal(skin.option('Title', 'Text'), 'COOLING: no sensor data', 'Title after a late download')
        T.equal(places((startCooling({ { CPU } }))), '154 - - - - - -', 'Only the CPU')
        T.equal(places((startCooling({ {} }))), '20 - 74 127 181 234 288', 'Before the first values')
    end)

    T.test('Cooling: fans that stand still', function()
        local function hardware(rpm, control) return { board('Other board'), chip('/lpc/a/0', {}, { { 'CPU Fan', rpm }, { 'System Fan #1', 0 } }, control and { control }), GPU } end
        local skin = startCooling({ hardware(900), hardware(0) })
        T.equal(skin.option('Fan1Value', 'Text'), 'stopped', 'A fan that was running')
        T.equal(skin.option('Title', 'Text'), 'COOLING: CPU Fan stopped', 'Title')
        T.equal(skin.option('Fan2Name', 'Text') .. ' ' .. skin.option('Fan2Value', 'Text'), 'GPU Fan off', 'A fan without a speed is left out')
        skin = startCooling({ hardware(900, 40), hardware(0, 0) })
        T.equal(skin.option('Fan1Value', 'Text'), 'off', 'A fan the mainboard has turned off')
        T.equal(skin.option('Title', 'Text'), 'COOLING: all fine', 'Title without a problem')
    end)

    T.test('Cooling: two graphics cards', function()
        local second = { 'AMD Y', '/gpu-amd/1', 'ati', { 'GPU Core', '/gpu-amd/1/temperature/0', '90,0 C' } }
        local skin = startCooling({ { CPU, GPU, second } })
        T.equal(skin.option('Area3Value', 'Text'), '90\176', 'The hotter one')
        T.equal(skin.option('Title', 'Text'), 'COOLING: GPU 2 90\176C', 'Title')
    end)
end

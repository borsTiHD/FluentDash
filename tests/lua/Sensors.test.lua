-- @Resources\Sensors\LibreHardwareMonitor\Sensors.lua
return function(T)
    local function start(running)
        local measures = { measureLHMProcess = { value = running }, measureA = { options = { SensorId = '/gpu/0/power/0' } },
            measureB = { options = { SensorId = '/gpu/0/temperature/1' } }, measureC = { options = { SensorId = '/gpu/0/missing/0' } },
            measureLHMData = { text = T.data.lhm({ { 'GPU', '/gpu/0', 'nvidia', { 'Power', '/gpu/0/power/0', '89,8 W' },
                { 'Hot', '/gpu/0/temperature/10', '99,0 C' }, { 'Cold', '/gpu/0/temperature/1', '-5,5 C' } } }) } }
        local skin = T.skin({ measures = measures, self = { Sensors = 'measureA | measureB | measureC' } })
        local script = T.load('@Resources\\Sensors\\LibreHardwareMonitor\\Sensors.lua', skin)
        script.Initialize()
        script.Read()
        return skin, script
    end

    T.test('Sensors: values are found by their ID', function()
        local skin, script = start(1)
        T.equal(skin.option('measureA', 'Formula'), '89.8', 'Power')
        T.equal(skin.option('measureB', 'Formula'), '-5.5', 'Temperature')
        T.equal(skin.option('measureC', 'Formula'), '0', 'Unknown sensor')
        script.Read()
        T.equal(#skin.log, 1, 'Messages about the unknown sensor')
        script.Offline()
        T.equal(skin.option('measureA', 'Formula'), '0', 'Power without LibreHardwareMonitor')
    end)

    T.test('Sensors: nothing is read after LibreHardwareMonitor was closed', function()
        T.equal(start(0).option('measureA', 'Formula'), nil, 'Power')
    end)
end

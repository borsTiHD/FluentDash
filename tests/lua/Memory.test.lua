-- RAMdash\RAMdash.lua and RAMdash\Details\RAMdetails.lua
return function(T)
    local function modules(list)
        local hardware = {}
        for i, m in ipairs(list) do
            local id = '/memory/dimm/' .. m[1]
            hardware[i] = { 'Module', id, 'ram', { 'DIMM', id .. '/temperature/0', m[2] .. ',0 C' }, { 'Limit', id .. '/temperature/3', '85,0 C' } }
        end
        return T.data.lhm(hardware)
    end

    local function start(text)
        local skin = T.skin({ measures = { measureLHMData = { text = text }, measureLHMProcess = { value = 1 } },
            meters = { RAMTemp = { options = { Text = '%1 C' } } } })
        local script = T.load('RAMdash\\RAMdash.lua', skin)
        script.Initialize()
        script.ReadSensors()
        return skin, script
    end

    T.test('RAM: hottest module in any slot', function()
        local skin, script = start(modules({ { 0, 44 }, { 2, 47 } }))
        T.equal(skin.option('measureRAMTemp', 'Formula'), '47.000', 'Temperature')
        T.equal(skin.visible.RAMTemp, true, 'Line')
        T.equal(skin.option('RAMTemp', 'Text'), '%1 C', 'Text')
        script.Offline()
        T.equal(skin.option('RAMTemp', 'Text'), '-', 'Text without LibreHardwareMonitor')
    end)

    T.test('RAM: modules without a sensor', function()
        T.equal(start(T.data.lhm({ { 'Module', '/memory/dimm/0', 'ram' } })).visible.RAMTemp, false, 'Line')
    end)

    T.test('RAM: lines of the details window', function()
        local running = 1
        local function lines(list)
            local skin = T.skin({ measures = function(name)
                return { text = name == 'measureLHMData' and modules(list) or '', value = name == 'measureLHMProcess' and running or 0 }
            end,
                variables = { RAMTempYellowStarts = 55, RAMTempRedStarts = 70, SkinUpdate = 1000, DetailsWidth = 600, DetailsHeight = 400 } })
            local script = T.load('RAMdash\\Details\\RAMdetails.lua', skin)
            script.Initialize()
            script.ReadSensors()
            script.D.show()
            return skin.option('HeatLabel', 'Text') .. ' ' .. skin.option('HeatValue', 'Text') .. ', '
                .. skin.option('HeatLabel2', 'Text') .. ' ' .. skin.option('HeatValue2', 'Text')
        end
        T.equal(lines({ { 1, 40 } }), 'Slot 1 40\176C, Module 2 -', 'One module')
        T.equal(lines({ { 1, 40 }, { 3, 42 } }), 'Slot 1 40\176C, Slot 3 42\176C', 'Two modules')
        T.equal(lines({ { 0, 40 }, { 1, 45 }, { 2, 43 }, { 3, 42 } }), 'Slot 0-1 45\176C, Slot 2-3 43\176C', 'Four modules')
        running = 0
        T.equal(lines({ { 1, 40 } }), 'Module 1 -, Module 2 -', 'A download that finishes after LibreHardwareMonitor was closed')
    end)
end

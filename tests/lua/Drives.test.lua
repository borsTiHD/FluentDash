-- SSDdash\Drives.lua
return function(T)
    local GB, MB = 1024 ^ 3, 1024 ^ 2

    -- drives = { letter, used, free, active, read, write, disk }
    local function start(drives, options)
        options = options or {}
        local measures = { measureLHMData = { text = options.sensors or '' }, measureLHMProcess = { value = 1 } }
        local letters = {}
        for i = 1, 12 do
            local d = drives[i] or {}
            letters[i] = d[1]
            for k, kind in ipairs({ 'Used', 'Free', 'Active', 'Read', 'Write' }) do measures['measureDrive' .. i .. kind] = { value = d[k + 1] or 0 } end
            measures['measureDisk' .. i] = { text = d[7] or '' }
        end
        for name, measure in pairs(options.measures or {}) do measures[name] = measure end
        local skin = T.skin({ measures = measures, variables = {
            DriveLetters = table.concat(letters), GraphColor1 = 'read', GraphColor2 = 'write', DriveLayout = 'Tiles', Columns = options.columns or 1,
            DriveWidth = 320, DriveHeight = 50, DriveRow = 60, DriveGap = 10, DriveYellowStarts = 80, DriveRedStarts = 90,
            SSDTempYellowStarts = 60, SSDTempRedStarts = 70, HDDTempYellowStarts = 45, HDDTempRedStarts = 55 } })
        local script = T.load('SSDdash\\Drives.lua', skin)
        script.Initialize()
        if options.sensors then script.Update() script.ReadLHM() end
        script.Update()
        return skin, script, measures
    end

    T.test('Drives: space and colors', function()
        local skin = start({ { 'C', 300 * GB, 700 * GB }, { 'D', 850 * GB, 150 * GB }, { 'E', 1900 * GB, 100 * GB }, { 'F' } })
        T.equal(skin.option('Drive1Free', 'Text'), '700 GB free', 'Free')
        T.equal(skin.option('Drive1Percent', 'Text'), '30%', 'Percent')
        T.equal(skin.option('Drive1Ring', 'LineColor'), 'green96', 'Ring of C')
        T.equal(skin.option('Drive2Ring', 'LineColor'), 'yellow96', 'Ring of D')
        T.equal(skin.option('Drive3Ring', 'LineColor'), 'red96', 'Ring of E')
        T.equal(skin.option('Drive4Free', 'Text'), '-', 'Drive without a size')
    end)

    T.test('Drives: size of the skin', function()
        local skin, script = start({ { 'C' }, { 'D' }, { 'E' }, { 'F' } }, { columns = 3 })
        T.equal(skin:GetVariable('BackgroundWidth'), '1020', 'Width')
        T.equal(skin:GetVariable('BackgroundHeight'), '138', 'Height')
        T.equal(skin.option('Drive4', 'X') .. ',' .. skin.option('Drive4', 'Y'), '20,74', 'Place of the fourth drive')
        T.equal(skin.visible.Drive4, true, 'Drive 4')
        -- Without F, the drives are searched every 10 updates
        skin:Bang('!SetVariable', 'DriveLetters', 'CDE')
        for _ = 1, 10 do script.Update() end
        T.equal(skin.visible.Drive4, false, 'Drive 4 after it was removed')
        T.equal(skin.option('Drive4', 'X') .. ',' .. skin.option('Drive4', 'Y'), '0,0', 'Place without a drive')
        T.equal(skin:GetVariable('BackgroundHeight'), '78', 'Height without the second row')
    end)

    T.test('Drives: activity', function()
        local skin = start({ { 'C', 1, 1, 50, 200 * MB, 1 * MB }, { 'D', 1, 1, 1, 0, 1500 * MB }, { 'E', 1, 1, 1, 0, 20 * 1024 }, { 'F', 1, 1, 0, 0, 0 } })
        T.equal(skin.option('Drive1State', 'Text'), 'Read 200 MB/s', 'C')
        T.equal(skin.option('Drive1State', 'FontColor'), 'read', 'Color of C')
        T.equal(skin.option('Drive2State', 'Text'), 'Write 1.46 GB/s', 'D')
        T.equal(skin.option('Drive2State', 'FontColor'), 'write', 'Color of D')
        T.equal(skin.option('Drive3State', 'Text'), 'Write 20 KB/s', 'E')
        T.equal(skin.option('Drive3State', 'FontColor'), 'dark', 'A small write does not light up E')
        T.equal(skin.option('Drive4State', 'Text'), 'Idle', 'F')
    end)

    local SENSORS = {
        { 'Fast SSD', '/nvme/3', 'hdd', { 'Temperature', '/nvme/3/temperature/0', '66,4 C' }, { 'Life', '/nvme/3/level/20', '97,0 %' },
            { 'Spare', '/nvme/3/level/100', '100,0 %' }, { 'Limit', '/nvme/3/level/101', '10,0 %' } },
        { 'Old SSD', '/ssd/1', 'hdd', { 'Temperature', '/ssd/1/temperature/0', '30,0 C' }, { 'Life', '/ssd/1/level/20', '8,0 %' } },
        { 'Disk', '/hdd/2', 'hdd', { 'Temperature', '/hdd/2/temperature/0', '56,0 C' } },
        { 'Worn SSD', '/nvme/4', 'hdd', { 'Spare', '/nvme/4/level/100', '5,0 %' }, { 'Limit', '/nvme/4/level/101', '10,0 %' } },
    }

    T.test('Drives: sensors belong to the Windows disk', function()
        local skin = start({ { 'C', 1, 1, 0, 0, 0, '3 C: E:' }, { 'D', 1, 1, 0, 0, 0, '1 D:' }, { 'E', 1, 1, 0, 0, 0, '3 C: E:' },
            { 'F', 1, 1, 0, 0, 0, '2 F:' }, { 'G', 1, 1, 0, 0, 0, '4 G:' }, { 'H', 1, 1, 0, 0, 0, '7 H:' } }, { sensors = T.data.lhm(SENSORS) })
        T.equal(skin.option('Drive1Temp', 'Text'), '66\176C', 'Temperature of C')
        T.equal(skin.option('Drive1Temp', 'FontColor'), 'yellow', 'Color of C')
        T.equal(skin.option('Drive3Temp', 'Text'), '66\176C', 'Temperature of E on the same disk')
        T.equal(skin.option('Drive2State', 'Text'), 'Life 8%', 'State of D')
        T.equal(skin.option('Drive2State', 'FontColor'), 'red', 'Color of the state of D')
        T.equal(skin.option('Drive4Temp', 'FontColor'), 'red', 'A hard disk has lower limits')
        T.equal(skin.option('Drive5State', 'Text'), 'Warning', 'State of G')
        T.equal(skin.option('Drive6Temp', 'Text'), '', 'Drive without sensors')
    end)

    T.test('Drives: no sensors after LibreHardwareMonitor was closed', function()
        local skin, script, measures = start({ { 'C', 1, 1, 0, 0, 0, '3 C:' } }, { sensors = T.data.lhm(SENSORS) })
        script.Offline()
        script.Update()
        T.equal(skin.option('Drive1Temp', 'Text'), '', 'Temperature')
        measures.measureLHMProcess.value = 0
        script.ReadLHM()
        script.Update()
        T.equal(skin.option('Drive1Temp', 'Text'), '', 'Temperature after a late download')
    end)

    T.test('Drives: other units of LibreHardwareMonitor', function()
        local skin = start({ { 'C', 1, 1, 0, 0, 0, '1 C:' } }, { sensors = T.data.lhm({ { 'SSD', '/nvme/1', 'hdd',
            { 'Temperature', '/nvme/1/temperature/0', '104,0 F' }, { 'Data Written', '/nvme/1/data/22', '20,0 TB' } } }) })
        T.equal(skin.option('Drive1Temp', 'Text'), '40\176C', 'Fahrenheit')
        T.equal(skin.option('Drive1', 'ToolTipText'):match('[%d.]+ TB written'), '20.5 TB written', 'Terabytes')
    end)

    T.test('Drives: a problem replaces the free space without the activity line', function()
        T.write('UserSettings.inc', '[Variables]\nSSDShowActivity=0\n')
        local skin = start({ { 'C', 1, 1, 0, 0, 0, '1 C:' }, { 'D', 1, 1 * GB } }, { sensors = T.data.lhm(SENSORS) })
        T.equal(skin.option('Drive1Free', 'Text'), 'Life 8%', 'C')
        T.equal(skin.option('Drive2Free', 'Text'), '1.0 GB free', 'D')
        T.equal(skin.visible.Drive1State, false, 'Activity line')
    end)
end

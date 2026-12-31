-- @Resources\Helpers.lua, @Resources\Details\Send.lua and the download in Sensors.inc
return function(T)
    local function load(options)
        local skin = T.skin(options or {})
        local env, module = T.load('@Resources\\Helpers.lua', skin)
        return module(skin), skin, env
    end

    T.test('Helpers: only changes are sent', function()
        local H, skin = load()
        H.set('Meter', 'X', 20)
        H.set('Meter', 'X', '20')
        T.equal(#skin.bangs, 1, 'Bangs for the same value')
        H.set('Meter', 'X', 21)
        T.equal(skin.option('Meter', 'X'), '21', 'New value')
    end)

    T.test('Helpers: formats', function()
        local H = load()
        T.equal(H.bytes(1.5 * 1024 ^ 4) .. ' ' .. H.bytes(20 * 1024 ^ 3) .. ' ' .. H.bytes(1), '1.50 TB 20.0 GB 1 KB', 'Sizes')
        T.equal(H.bytes(99.9 * 1024 ^ 3) .. ' ' .. H.bytes(236.4 * 1024 ^ 3) .. ' ' .. H.bytes(1000 * 1024 ^ 3) .. ' ' .. H.bytes(512 * 1024 ^ 2),
            '99.9 GB 236 GB 0.98 TB 512 MB', 'Sizes at the limits')
        T.equal(H.rate(150 * 1024 ^ 2) .. ' ' .. H.rate(1.5 * 1024 ^ 2) .. ' ' .. H.rate(0), '150 MB/s 1.5 MB/s 0 KB/s', 'Rates')
        T.equal(H.bits(2.5e9) .. ' ' .. H.bits(3e6) .. ' ' .. H.bits(4000), '2.5 Gbit/s 3.0 Mbit/s 4 kbit/s', 'Bit rates')
        T.equal(H.format('%.0f', nil) .. ' ' .. H.format(H.rate, 1024), '- 1 KB/s', 'Without a value and with a function')
        T.equal(H.level(80, '80', '90') .. ' ' .. H.level(90, 80, 90) .. ' ' .. H.level(nil, 80, 90, 'dark'), 'yellow red dark', 'Colors')
    end)

    T.test('Helpers: highest values start after a few updates', function()
        local H = load()
        H.track('x', 99)
        for _ = 1, 4 do H.count() end
        H.track('x', 10)
        H.track('x', 30)
        T.equal(H.max('x') .. ', ' .. H.rangeText('x', '%.0f'), '30, 10 - 30', 'Range')
    end)

    T.test('Helpers: hardware with its kind', function()
        local H = load({ measures = { measureLHMData = { text = T.data.lhm({ { 'Chip', '/lpc/a/0', 'chip' },
            { 'Disk ', '/hdd/2', 'hdd', { 'Written', '/hdd/2/data/22', '2,0 GB' }, { 'Heat', '/hdd/2/temperature/0', '104,0 F' } } }) } } })
        local list = {}
        H.hardware('^/', function(id, name, sensors, icon) list[#list + 1] = id .. ' ' .. name .. ' ' .. #sensors .. ' ' .. icon end)
        T.equal(table.concat(list, ', '), '/lpc/a/0 Chip 0 chip, /hdd/2 Disk 2 hdd', 'All')
        H.hardware('^/hdd/', function(_, _, sensors) T.equal(sensors[1].value .. ' ' .. sensors[2].value, '2048 40', 'Units') end)
    end)

    T.test('Helpers: Rainmeter.ini', function()
        -- UTF-16, the zeros are left out
        T.write('Rainmeter.ini', ('[Rainmeter]\nX=1\n[FrostDash\\CPUdash]\nActive=1\n[Other]\nActive=2\n'):gsub('.', '%0%%z'):gsub('%%z', '\0'))
        local H = load({ variables = { SETTINGSPATH = T.work } })
        T.equal(H.rainmeterIni()('FrostDash\\CPUdash'):match('\nActive=(%d)'), '1', 'Active')
        T.equal(H.rainmeterIni()('Missing'), nil, 'A skin that was never loaded')
        os.remove(T.work .. 'Rainmeter.ini')
        T.equal(H.rainmeterIni(), nil, 'Without the file')
    end)

    T.test('Send: only while the window is loaded', function()
        local skin, changes = T.skin({ variables = { ROOTCONFIG = 'FrostDash' } }), 0
        local _, module = T.load('@Resources\\Details\\Send.lua', skin)
        local send, details = module(skin, 'X\\Details', function() changes = changes + 1 end)
        send({ 1 })
        T.equal(#skin.bangs, 0, 'Before it is loaded')
        details(true)
        send({ a = 'b' })
        T.equal(skin.bangs[1], '!CommandMeasure measureDetails Receive({["a"]="b"}) FrostDash\\X\\Details', 'Bang')
        details(false)
        send({ 1 })
        T.equal(#skin.bangs .. ' ' .. changes, '1 2', 'After it was closed')
    end)

    T.test('Sensors: a download that finishes after LibreHardwareMonitor was closed', function()
        local file = assert(io.open(T.root .. '@Resources\\Sensors\\LibreHardwareMonitor\\Sensors.inc'))
        local command = file:read('*a'):match('\nFinishAction=%[!CommandMeasure #SensorScript# "(.-)"%]')
        file:close()
        local process, reads = { value = 1 }, 0
        local run = setfenv(assert(loadstring(command)), { SKIN = T.skin({ measures = { measureLHMProcess = process } }), ReadSensors = function() reads = reads + 1 end })
        run()
        T.equal(reads, 1, 'While it is running')
        process.value = 0
        run()
        T.equal(reads, 1, 'After it was closed')
    end)
end

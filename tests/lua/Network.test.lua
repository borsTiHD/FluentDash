-- NETWORKdash\NETdash.lua
return function(T)
    local function start(measures)
        local skin = T.skin({ measures = measures })
        local script = T.load('NETWORKdash\\NETdash.lua', skin)
        script.Initialize()
        return skin, script
    end

    T.test('Network: answer of the FRITZ!Box', function()
        local skin, script = start({ measureFritzLine = { text = '<NewByteSendRate>125000</NewByteSendRate><NewByteReceiveRate>2500000</NewByteReceiveRate>'
            .. '<NewX_AVM_DE_TotalBytesSent64>5000000000</NewX_AVM_DE_TotalBytesSent64><NewX_AVM_DE_TotalBytesReceived64>9000000000</NewX_AVM_DE_TotalBytesReceived64>'
            .. '<NewX_AVM_DE_WANAccessType>DSL</NewX_AVM_DE_WANAccessType><NewX_AVM_DE_Layer1DownstreamMaxBitRate64>267000000</NewX_AVM_DE_Layer1DownstreamMaxBitRate64>'
            .. '<NewX_AVM_DE_Layer1UpstreamMaxBitRate64>43000000</NewX_AVM_DE_Layer1UpstreamMaxBitRate64>' } })
        script.Line()
        T.equal(skin.option('measureWANdown', 'Formula'), '20000000', 'Down in bits')
        T.equal(skin.option('measureWANup', 'Formula'), '1000000', 'Up in bits')
        T.equal(skin.option('measureTotalDown', 'Formula'), '9000000000', 'Received')
        T.equal(skin.option('NETtitle', 'Text'), 'DSL: 267 down | 43 up Mbit/s', 'Title')
    end)

    T.test('Network: the FRITZ!Box is offline after three failures', function()
        local skin, script = start({ measureFritzLine = {} })
        script.Line()
        script.Line()
        T.equal(skin.option('measureFritzOK', 'Formula'), nil, 'State after two')
        script.Line()
        T.equal(skin.option('measureFritzOK', 'Formula'), '0', 'State after three')
        T.equal(skin.option('NETtitle', 'Text'), 'NETWORK', 'Title')
    end)

    T.test('Network: connection time', function()
        local status = {}
        local skin, script = start({ measureFritzStatus = status })
        local function answer(state, seconds)
            status.text = '<NewConnectionStatus>' .. state .. '</NewConnectionStatus><NewUptime>' .. seconds .. '</NewUptime><NewExternalIPAddress>203.0.113.42</NewExternalIPAddress>'
            script.Status()
            return skin.option('Online', 'Text')
        end
        T.equal(answer('Connected', 12 * 86400 + 7 * 3600 + 59), '12d 7h', 'Days')
        T.equal(answer('Connected', 3 * 3600 + 5 * 60), '3h 5m', 'Hours')
        T.equal(answer('Disconnected', 0), 'Offline', 'Without a connection')
        T.equal(skin.option('measureWANIP', 'String'), '203.0.113.42', 'Address')
    end)

    T.test('Network: ping and loss', function()
        local ping = { value = 12 }
        local skin, script = start({ measurePing = ping })
        for _ = 1, 9 do script.Ping() end
        T.equal(skin.option('PingValue', 'Text'), '12 ms', 'Ping')
        T.equal(skin.option('PingQuality', 'Text'), 'Great', 'Quality')
        ping.value = -1
        script.Ping()
        T.equal(skin.option('PingValue', 'Text'), 'Timeout', 'Ping without an answer')
        T.equal(skin.option('measureLoss', 'Formula'), '10', 'Loss')
        T.equal(skin.option('Loss', 'FontColor'), 'red', 'Color of the loss')
    end)
end

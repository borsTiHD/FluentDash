-- Reads the answers of the FRITZ!Box and the ping results for NETdash.ini.

local PING_WINDOW = 30      -- pings used for the packet loss
local MAX_FAILURES = 3      -- failed requests in a row until the FRITZ!Box counts as offline

local pings, failures = {}, 0

-- Values for the details window, they are sent after every change
local net = { pingCount = 0 }
local H, send
local function publish() send(net) end

local function set(measure, value) H.set(measure, 'Formula', string.format('%.0f', value)) end

local function meter(name, text, color)
    H.set(name, 'Text', text)
    H.set(name, 'FontColor', color or H.var('textColor'))
end

local function answer(measure)
    return SKIN:GetMeasure(measure):GetStringValue() or ''
end

local function number(xml, tag)
    return tonumber(xml:match('<New' .. tag .. '>(%d+)<'))
end

function Initialize()
    H = dofile(SKIN:GetVariable('@') .. 'Helpers.lua')(SKIN)
    send, Details = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'NETWORKdash\\Details', publish)
end

function Update()
    return 0
end

-- Throughput, sync speed and traffic counters
function Line()
    local xml = answer('measureFritzLine')
    local down, up = number(xml, 'ByteReceiveRate'), number(xml, 'ByteSendRate')
    if not down or not up then
        failures = failures + 1
        if failures == MAX_FAILURES then
            net.ok = false
            publish()
            for _, m in ipairs({'FritzOK', 'WANdown', 'WANup', 'SyncDown', 'SyncUp', 'TotalDown', 'TotalUp'}) do set('measure' .. m, 0) end
            meter('NETtitle', 'NETWORK', H.var('textColorDark'))
            meter('Online', '-')
            H.set('measureWANIP', 'String', '-')
        end
        return
    end
    failures = 0
    local syncDown = number(xml, 'X_AVM_DE_Layer1DownstreamMaxBitRate64') or 0
    local syncUp = number(xml, 'X_AVM_DE_Layer1UpstreamMaxBitRate64') or 0
    set('measureFritzOK', 1)
    net.ok, net.down, net.up, net.syncDown, net.syncUp = true, down * 8, up * 8, syncDown, syncUp
    net.totalDown, net.totalUp = number(xml, 'X_AVM_DE_TotalBytesReceived64'), number(xml, 'X_AVM_DE_TotalBytesSent64')
    net.kind = xml:match('<NewX_AVM_DE_WANAccessType>(%w+)<') or 'NETWORK'
    publish()
    set('measureWANdown', down * 8)
    set('measureWANup', up * 8)
    set('measureSyncDown', syncDown)
    set('measureSyncUp', syncUp)
    set('measureTotalDown', number(xml, 'X_AVM_DE_TotalBytesReceived64') or 0)
    set('measureTotalUp', number(xml, 'X_AVM_DE_TotalBytesSent64') or 0)
    if syncDown > 0 then
        local kind = xml:match('<NewX_AVM_DE_WANAccessType>(%w+)<') or 'NETWORK'
        meter('NETtitle', string.format('%s: %.0f down | %.0f up Mbit/s', kind, syncDown / 1e6, syncUp / 1e6), H.var('textColorDark'))
    end
end

-- Connection time and external IP
function Status()
    local xml = answer('measureFritzStatus')
    local status = xml:match('<NewConnectionStatus>(%w+)<')
    if not status then return end
    net.status, net.online, net.ip = status, nil, xml:match('<NewExternalIPAddress>([%d%.]+)<')
    if status == 'Connected' then
        local s = number(xml, 'Uptime') or 0
        local d, h, m = math.floor(s / 86400), math.floor(s % 86400 / 3600), math.floor(s % 3600 / 60)
        meter('Online', d > 0 and string.format('%dd %dh', d, h) or string.format('%dh %dm', h, m))
        net.online = string.format('%dd %dh %dm', d, h, m)
    else
        meter('Online', 'Offline', H.var('RedColor'))
    end
    H.set('measureWANIP', 'String', xml:match('<NewExternalIPAddress>([%d%.]+)<') or '-')
    publish()
end

-- Color of the time of a ping in milliseconds, without an answer it is negative
local function pingColor(ms, yellow, red) return H.level(ms < 0 and red or ms, yellow, red) end

function Ping()
    local ms = SKIN:GetMeasure('measurePing'):GetValue()
    table.insert(pings, ms)
    if #pings > PING_WINDOW then table.remove(pings, 1) end
    local lost = 0
    for _, p in ipairs(pings) do if p < 0 then lost = lost + 1 end end
    local loss = lost / #pings * 100
    set('measureLoss', loss)
    net.ping, net.loss, net.pingCount = ms, loss, net.pingCount + 1
    net.pingColor, net.lossColor = pingColor(ms, 50, 100), H.level(loss, 1, 10)
    publish()
    H.set('Loss', 'FontColor', net.lossColor)
    if ms < 0 then
        meter('PingValue', 'Timeout', net.pingColor)
        meter('PingQuality', '-', H.var('textColorDark'))
    else
        meter('PingValue', string.format('%.0f ms', ms), net.pingColor)
        meter('PingQuality', ms <= 30 and 'Great' or ms < 50 and 'Good' or ms < 100 and 'Middle' or 'Bad', H.var('textColorDark'))
    end
end

function PingRouter()
    local ms = SKIN:GetMeasure('measurePingRouter'):GetValue()
    net.router, net.routerColor = ms, pingColor(ms, 20, 100)
    publish()
    meter('Router', ms < 0 and 'Timeout' or string.format('%.0f ms', ms), net.routerColor)
end

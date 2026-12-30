-- Reads the answers of the FRITZ!Box and the ping results for NETdash.ini.

local PING_WINDOW = 30      -- pings used for the packet loss
local MAX_FAILURES = 3      -- failed requests in a row until the FRITZ!Box counts as offline

local pings, failures = {}, 0

-- Values for the details window, see OnRefreshAction in NETdash.ini
local net = { pingCount = 0 }
local send
local details = false
local function publish() if details then send(net) end end
function Details(loaded)
    details = loaded
    publish()
end

local function set(measure, value)
    SKIN:Bang('!SetOption', measure, 'Formula', string.format('%.0f', value))
end

local function meter(name, text, color)
    SKIN:Bang('!SetOption', name, 'Text', text)
    SKIN:Bang('!SetOption', name, 'FontColor', SKIN:GetVariable(color or 'textColor'))
end

local function answer(measure)
    return SKIN:GetMeasure(measure):GetStringValue() or ''
end

local function number(xml, tag)
    return tonumber(xml:match('<New' .. tag .. '>(%d+)<'))
end

function Initialize()
    send = dofile(SKIN:GetVariable('@') .. 'Details\\Send.lua')(SKIN, 'NETWORKdash\\Details')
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
            meter('NETtitle', 'NETWORK', 'textColorDark')
            meter('Online', '-')
            SKIN:Bang('!SetOption', 'measureWANIP', 'String', '-')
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
        meter('NETtitle', string.format('%s: %.0f down | %.0f up Mbit/s', kind, syncDown / 1e6, syncUp / 1e6), 'textColorDark')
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
        meter('Online', 'Offline', 'RedColor')
    end
    SKIN:Bang('!SetOption', 'measureWANIP', 'String', xml:match('<NewExternalIPAddress>([%d%.]+)<') or '-')
    publish()
end

local function pingColor(ms, yellow, red)
    return ms >= red and 'RedColor' or ms >= yellow and 'YellowColor' or 'textColor'
end

function Ping()
    local ms = SKIN:GetMeasure('measurePing'):GetValue()
    table.insert(pings, ms)
    if #pings > PING_WINDOW then table.remove(pings, 1) end
    local lost = 0
    for _, p in ipairs(pings) do if p < 0 then lost = lost + 1 end end
    local loss = lost / #pings * 100
    set('measureLoss', loss)
    net.ping, net.loss, net.pingCount = ms, loss, net.pingCount + 1
    publish()
    SKIN:Bang('!SetOption', 'Loss', 'FontColor', SKIN:GetVariable(pingColor(loss, 1, 10)))
    if ms < 0 then
        meter('PingValue', 'Timeout', 'RedColor')
        meter('PingQuality', '-', 'textColorDark')
    else
        meter('PingValue', string.format('%.0f ms', ms), pingColor(ms, 50, 100))
        meter('PingQuality', ms <= 30 and 'Great' or ms < 50 and 'Good' or ms < 100 and 'Middle' or 'Bad', 'textColorDark')
    end
end

function PingRouter()
    local ms = SKIN:GetMeasure('measurePingRouter'):GetValue()
    net.router = ms
    publish()
    if ms < 0 then meter('Router', 'Timeout', 'RedColor')
    else meter('Router', string.format('%.0f ms', ms), pingColor(ms, 20, 100)) end
end

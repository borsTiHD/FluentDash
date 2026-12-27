-- Values for the details window of NETdash. Everything that is not special to the network is in @Resources\Details\Details.lua.
-- NETdash.lua asks the FRITZ!Box, this script gets its answers and the ping results through Receive().

local PINGS = 120              -- pings used for average and jitter
local net = {}                 -- values of NETdash
local pings, pingCount = {}, nil
local session = {}             -- traffic since the start in bytes
local set, value, var

-- Called by NETdash.lua
function Receive(values)
    net = values
end

local function readPing()
    if net.pingCount == pingCount or not net.ping then return end
    pingCount = net.pingCount
    if net.ping < 0 then return end
    pings[#pings + 1] = net.ping
    if #pings > PINGS then table.remove(pings, 1) end
    D.track('ping', net.ping)
end

local function average()
    if #pings == 0 then return nil end
    local sum = 0
    for _, ping in ipairs(pings) do sum = sum + ping end
    return sum / #pings
end

-- Average difference between two pings in a row
local function jitter()
    if #pings < 2 then return nil end
    local sum = 0
    for i = 2, #pings do sum = sum + math.abs(pings[i] - pings[i - 1]) end
    return sum / (#pings - 1)
end

-- Traffic of the FRITZ!Box since the start. Its counters start again at 0 when the box restarts.
local function sinceStart(key)
    local total = net.ok and net[key]
    if not total or total == 0 then return end
    local s = session[key]
    if not s then
        s = { last = total, sum = 0 }
        session[key] = s
    end
    s.sum = s.sum + (total >= s.last and total - s.last or total)
    s.last = total
    return s.sum
end

local function sessionValue(key) return session[key] and session[key].sum end
local function positive(v) return v and v > 0 and v or nil end

local function show()
    set('Title', 'Text', net.ok and positive(net.syncDown)
        and string.format('%s: %.1f down | %.1f up Mbit/s', net.kind, net.syncDown / 1e6, net.syncUp / 1e6) or 'NETWORK')
    set('DownValue', 'Text', D.format(D.bits, net.ok and net.down))
    set('DownValue2', 'Text', D.bits(value('PCdown')))
    set('DownRange', 'Text', 'max ' .. D.format(D.bits, D.max('down')))
    set('UpValue', 'Text', D.format(D.bits, net.ok and net.up))
    set('UpValue2', 'Text', D.bits(value('PCup')))
    set('UpRange', 'Text', 'max ' .. D.format(D.bits, D.max('up')))
    set('PingValue', 'Text', net.ping and net.ping < 0 and 'Timeout' or D.format('%.0f ms', net.ping))
    set('PingValue', 'FontColor', D.level(net.ping and net.ping < 0 and 999 or net.ping, 50, 100))
    set('PingValue2', 'Text', net.router and net.router < 0 and 'Timeout' or D.format('%.0f ms', net.router))
    set('PingValue2', 'FontColor', D.level(net.router and net.router < 0 and 999 or net.router, 20, 100))
    set('PingRange', 'Text', D.rangeText('ping', '%.0f', true))
    set('ConnectionsValue', 'Text', string.format('%.0f', value('Connections')))
    set('ConnectionsRange', 'Text', D.rangeText('connections', '%.0f', true))
    set('LossNow', 'FontColor', D.level(net.loss, 1, 10))
    set('StatusNow', 'FontColor', net.status and net.status ~= 'Connected' and var('RedColor') or var('textColor'))
    for _, name in ipairs({ 'LineSessionDown', 'LineSessionUp', 'PCSessionDown', 'PCSessionUp' }) do
        set(name .. 'Name', 'Text', (name:find('Down') and 'Received' or 'Sent') .. ' since ' .. D.since())
    end
end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    set, value, var, D.show = D.set, D.value, D.var, show
    session.pcDown, session.pcUp = { sum = 0 }, { sum = 0 }
    local function text(key, name) return { key, function()
        local s = D.measure(name):GetStringValue()
        return s ~= '' and s or nil
    end, '%s' } end
    D.rows({
        { 'Status', function() return net.ok and net.status end, '%s' },
        { 'Online', function() return net.ok and net.online end, '%s' },
        { 'External', function() return net.ok and net.ip end, '%s' },
        { 'SyncDown', function() return net.ok and positive(net.syncDown) end, D.bits },
        { 'SyncUp', function() return net.ok and positive(net.syncUp) end, D.bits },
        { 'TotalDown', function() return net.ok and positive(net.totalDown) end, D.bytes },
        { 'TotalUp', function() return net.ok and positive(net.totalUp) end, D.bytes },
        { 'LineSessionDown', function() return sessionValue('totalDown') end, D.bytes },
        { 'LineSessionUp', function() return sessionValue('totalUp') end, D.bytes },
        text('Adapter', 'Adapter'), text('Internal', 'IP'), text('Gateway', 'Gateway'), text('DNS', 'DNS'),
        { 'Link', function() return positive(value('LinkSpeed')) end, D.bits },
        { 'PCSessionDown', function() return sessionValue('pcDown') end, D.bytes },
        { 'PCSessionUp', function() return sessionValue('pcUp') end, D.bytes },
        { 'Segments', function() return value('Segments') end, '%.0f / s', '%.0f' },
        { 'Retransmitted', function() return value('Retransmitted') end, '%.1f / s', '%.1f' },
        { 'Average', average, '%.1f ms' },
        { 'Jitter', jitter, '%.1f ms' },
        { 'Loss', function() return net.loss end, '%.0f%%', '%.0f' },
        { 'RouterPing', function() return net.router and net.router >= 0 and net.router or nil end, '%.0f ms', '%.0f' }
    })
end

function Update()
    readPing()
    local seconds = tonumber(var('SkinUpdate')) / 1000
    session.pcDown.sum = session.pcDown.sum + value('PCdown') * seconds / 8
    session.pcUp.sum = session.pcUp.sum + value('PCup') * seconds / 8
    sinceStart('totalDown')
    sinceStart('totalUp')

    local down, up = net.ok and net.down or value('PCdown'), net.ok and net.up or value('PCup')
    D.graph('GraphDown', down)
    D.graph('GraphUp', up)
    D.graph('GraphPing', net.ping and math.max(net.ping, 0))
    D.graph('GraphRouter', net.router and math.max(net.router, 0))
    D.track('down', down)
    D.track('up', up)
    D.track('connections', value('Connections'))
    return D.update()
end

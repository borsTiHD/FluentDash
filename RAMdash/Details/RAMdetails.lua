-- Values for the details window of RAMdash. Everything that is not special to the RAM is in @Resources\Details\Details.lua.

local PAGE = 4096              -- bytes per memory page
local modules = {}             -- temperature of the modules, in the order of their slots
local set, value, var

-- LibreHardwareMonitor: called when data.json was downloaded
function ReadSensors()
    local new = {}
    D.hardware('^/memory/dimm/%d+$', function(id, _, sensors)
        local module = { slot = id:match('%d+$') }
        for _, s in ipairs(sensors) do
            if s.id == id .. '/temperature/0' then module.temp = s.value
            elseif s.name == 'Thermal Sensor High Limit' then module.limit = s.value end
        end
        if module.temp then new[#new + 1] = module end
    end)
    modules = new
end

function Offline()
    modules = {}
end

local function percent(name) return value(name) / math.max(value(name .. 'Total'), 1) * 100 end
local function gigabytes(v) return v / 1024 ^ 3 end

local function show()
    set('UsedValue', 'Text', string.format('%.0f%%', percent('RAM')))
    set('UsedValue2', 'Text', string.format('%.1f GB', gigabytes(value('RAM'))))
    set('UsedRange', 'Text', D.rangeText('used', '%.0f%%', true))
    set('ReservedValue', 'Text', string.format('%.0f%%', percent('Commit')))
    set('ReservedValue2', 'Text', string.format('%.0f%%', value('PageFile')))
    set('ReservedRange', 'Text', D.highest('commit', '%.0f%%'))
    set('PagingValue', 'Text', D.rate(value('PagesIn') * PAGE))
    set('PagingValue2', 'Text', D.rate(value('PagesOut') * PAGE))
    set('PagingRange', 'Text', D.highest('pagesIn', D.rate))
    for i = 1, 2 do
        local module, n = modules[i], i == 1 and '' or i
        set('HeatLabel' .. n, 'Text', module and 'Slot ' .. module.slot or 'Module ' .. i)
        set('HeatValue' .. n, 'Text', D.format('%.0f\176C', module and module.temp))
        if module and module.limit then set('HeatValue' .. n, 'FontColor', D.level(module.temp, module.limit - 5, module.limit)) end
    end
    set('HeatRange', 'Text', D.rangeText('heat', '%.0f', true))
    D.programs('Top', 8, D.bytes)
    D.programs('TopCommit', 8, D.bytes)
end

function Initialize()
    D = dofile(SKIN:GetVariable('@') .. 'Details\\Details.lua')(SKIN)
    set, value, var, D.show = D.set, D.value, D.var, show
    local function row(key, get) return { key, get, D.bytes, D.bytes } end
    D.rows({
        row('Available', function() return value('RAMTotal') - value('RAM') end),
        row('Standby', function() return value('Standby1') + value('Standby2') + value('Standby3') end),
        row('Modified', function() return value('Modified') end),
        row('Unused', function() return value('Unused') end),
        { 'CommitLimit', function() return value('CommitTotal') end, D.bytes },
        { 'PageFileSize', function() return math.max(value('CommitTotal') - value('RAMTotal'), 0) end, D.bytes },
        row('PagedPool', function() return value('PagedPool') end),
        row('NonPagedPool', function() return value('NonPagedPool') end)
    })
end

function Update()
    if not D.lhm then
        local temp = D.measure('RAMTemp') and value('RAMTemp') or 0
        modules = temp > 0 and { { slot = '-', temp = temp } } or {}
    end
    local first, second = modules[1] and modules[1].temp, modules[2] and modules[2].temp
    D.graph('GraphUsed', percent('RAM'))
    D.graph('GraphCommit', percent('Commit'))
    D.graph('GraphHeat1', first)
    D.graph('GraphHeat2', second)
    D.track('used', percent('RAM'))
    D.track('commit', percent('Commit'))
    D.track('pagesIn', value('PagesIn') * PAGE)
    D.track('heat', first and math.max(first, second or 0))
    return D.update()
end

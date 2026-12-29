-- Shared by CPUdash and its details window: finds the cores of the CPU, assigns the load measures and reads the sensors.
--
-- C = dofile(SKIN:GetVariable('ROOTCONFIGPATH') .. 'CPUdash\\Cores.lua')(SKIN, D)
-- C.update() returns true if the cores have changed since the last call. The script of the skin has to define the global
-- functions ReadSensors, Offline (LibreHardwareMonitor) and ReadTopology (CoreMeasures.inc).
--
-- C.list = all cores that are shown, faster ones first: { name, threads, fast }. The position in it is the number of
--          the measures: measureCore<n> = load, measureCore<n>T1 and T2 = load of the threads
-- C.fast, C.slow = number of P- and E-cores. A CPU with only one kind of cores has slow = 0.
-- C.now  = sensor values: power, coresPower, voltage, margin, pump, fan, temperature (the whole CPU), clock[n], temp[n]

return function(SKIN, D)
    local PLACES = 32              -- cores in CoreMeasures.inc, CoreTiles.inc, CPUdetails.ini and CPU.inc of HWiNFO
    local C = { list = {}, fast = 0, slow = 0, places = PLACES, now = { clock = {}, temp = {} } }
    local file = SKIN:GetVariable('ROOTCONFIGPATH') .. 'CPUdash\\Cores.txt'
    local order = {}               -- order[i] = position in C.list of the i-th core as Windows counts them
    local started, changed = false, false

    local function threadCount() return tonumber(SKIN:ReplaceVariables('%NUMBER_OF_PROCESSORS%')) or 1 end

    -- The saved cores are only valid for the same CPU with the same number of threads
    local function key() return D.measure('CPUname'):GetStringValue() .. '|' .. threadCount() end

    -- One line per core, "class;thread,thread", see Topology.ps1
    local function parse(text)
        local cores = {}
        for class, threads in text:gmatch('(%d+);([%d,]+)') do
            local core = { class = tonumber(class), threads = {}, index = #cores + 1 }
            for thread in threads:gmatch('%d+') do core.threads[#core.threads + 1] = tonumber(thread) + 1 end
            cores[#cores + 1] = core
        end
        return cores
    end

    local function assign(cores)
        local best, list, counts = 0, {}, { P = 0, E = 0, C = 0 }
        local uniform = true
        for _, core in ipairs(cores) do
            best = math.max(best, core.class)
            uniform = uniform and core.class == cores[1].class
        end
        for _, fast in ipairs({ true, false }) do
            for _, core in ipairs(cores) do
                if (core.class == best) == fast then
                    local kind = uniform and 'C' or fast and 'P' or 'E'
                    counts[kind] = counts[kind] + 1
                    core.fast, core.name = fast, kind .. counts[kind]
                    list[#list + 1] = core
                end
            end
        end
        if #list > PLACES then print('Only the first ' .. PLACES .. ' of ' .. #list .. ' cores are shown') end

        order, C.list, C.fast, C.slow = {}, {}, 0, 0
        for i, core in ipairs(list) do
            order[core.index] = i
            if i <= PLACES then
                C.list[i] = core
                C[core.fast and 'fast' or 'slow'] = C[core.fast and 'fast' or 'slow'] + 1
            end
        end
        for i = 1, PLACES do
            for t = 1, 2 do
                local measure, thread = 'measureCore' .. i .. 'T' .. t, C.list[i] and C.list[i].threads[t]
                if thread then SKIN:Bang('!SetOption', measure, 'Processor', thread) end
                SKIN:Bang(thread and '!EnableMeasure' or '!DisableMeasure', measure)
            end
            SKIN:Bang(C.list[i] and '!EnableMeasure' or '!DisableMeasure', 'measureCore' .. i)
            -- CPU.inc of HWiNFO has a clock and a temperature for every place
            for _, kind in ipairs({ 'Clock', 'Temp' }) do
                if D.measure('HWiNFO' .. kind .. i) then
                    SKIN:Bang(C.list[i] and '!EnableMeasure' or '!DisableMeasure', 'measureHWiNFO' .. kind .. i)
                end
            end
        end
        changed = true
    end

    -- Topology.ps1 has finished
    function C.readTopology()
        local cores = parse(D.measure('Topology'):GetStringValue())
        if #cores > 0 then
            local target = io.open(file, 'w')
            if target then
                target:write(key(), '\n')
                for _, core in ipairs(cores) do
                    local threads = {}
                    for i, thread in ipairs(core.threads) do threads[i] = thread - 1 end
                    target:write(core.class, ';', table.concat(threads, ','), '\n')
                end
                target:close()
            end
        else
            print('The cores of the CPU could not be read, every thread is shown as a core')
            for i = 1, threadCount() do cores[i] = { class = 0, threads = { i }, index = i } end
        end
        assign(cores)
    end

    function C.update()
        if not started then
            started = true
            local source = io.open(file, 'r')
            local saved, text = source and source:read('*l'), source and source:read('*a')
            if source then source:close() end
            local cores = saved == key() and parse(text) or {}
            if #cores > 0 then assign(cores) else SKIN:Bang('!CommandMeasure', 'measureTopology', 'Run') end
        end
        local result = changed
        changed = false
        return result
    end

    ---------------------------------------------------------------- Sensors

    -- Position of a core in C.list. Intel: "P-Core #1", "E-Core #1" or "CPU Core #1", AMD: "Core #1"
    local function find(name)
        local kind, number = name:match('^(%u?%u?)%-?%s?Core #(%d+)$')
        if not kind then kind, number = '', name:match('^CPU Core #(%d+)$') end
        number = tonumber(number)
        if not number then return end
        if kind == 'P' then return number <= C.fast and number or nil end
        if kind == 'E' then return number <= C.slow and C.fast + number or nil end
        return kind == '' and order[number] or nil
    end

    local POWER = { ['CPU Package'] = 'power', ['Package'] = 'power', ['CPU Cores'] = 'coresPower' }
    local WHOLE = { 'Core (Tctl/Tdie)', 'Core (Tctl)', 'Core (Tdie)', 'CPU Package' }

    -- LibreHardwareMonitor: data.json was downloaded
    function C.readSensors()
        local new, whole = { clock = {}, temp = {} }, {}
        D.hardware('^/%a*cpu/0$', function(_, _, sensors)
            for _, s in ipairs(sensors) do
                local kind = s.id:match('/(%a+)/%d+$')
                local core = find(s.name)
                if kind == 'clock' then if core then new.clock[core] = s.value end
                elseif kind == 'temperature' then
                    whole[s.name] = s.value
                    if core then new.temp[core] = s.value
                    elseif s.name:find('Distance to TjMax') then new.margin = math.min(new.margin or s.value, s.value) end
                elseif kind == 'power' and POWER[s.name] then new[POWER[s.name]] = s.value
                elseif kind == 'voltage' and (s.name == 'CPU Core' or s.name:find('^Core %(SVI')) then new.voltage = s.value end
            end
        end)
        for _, name in ipairs(WHOLE) do new.temperature = new.temperature or whole[name] end
        D.hardware('^/lpc/', function(_, _, sensors)
            for _, s in ipairs(sensors) do
                if s.id == D.var('LHM-MOBO-PUMP-Fan') then new.pump = s.value * tonumber(D.var('PumpRpmFactor'))
                elseif s.id == D.var('LHM-MOBO-SYS1-Fan') then new.fan = s.value end
            end
        end)
        C.now = new
    end

    -- LibreHardwareMonitor is not running or its web server is not reachable
    function C.offline() C.now = { clock = {}, temp = {} } end

    -- HWiNFO: only the sensors that are set in Variables.inc, 0 = not available
    function C.readHWiNFO()
        local function get(name)
            local value = D.measure('HWiNFO' .. name) and D.value('HWiNFO' .. name) or 0
            return value > 0 and value or nil
        end
        local new = { clock = {}, temp = {}, power = get('Power'), pump = get('Pump'), fan = get('Fan') }
        if new.pump then new.pump = new.pump * tonumber(D.var('PumpRpmFactor')) end
        for i = 1, #C.list do new.clock[i], new.temp[i] = get('Clock' .. i), get('Temp' .. i) end
        C.now = new
    end

    -- Highest value of the cores first to last, key = 'clock' or 'temp'
    function C.highest(key, first, last)
        local result
        for i = first or 1, last or #C.list do
            local value = C.now[key][i]
            if value and (not result or value > result) then result = value end
        end
        return result
    end

    return C
end

-- Reads the fans and temperatures of the mainboard from data.json of LibreHardwareMonitor. Used by COOLINGdash and CPUdash.
--
-- B = dofile(SKIN:GetVariable('@') .. 'Sensors\\LibreHardwareMonitor\\Board.lua')(H)   H = Helpers.lua or Details.lua
-- B.read() returns two lists:
--   temperatures = { key, name, value, limits }, limits = "Board", "System" (air in the case) or nil if nobody knows what it measures
--   fans         = { key, name, rpm, pump, expected, resting }
--     expected = set in Variables.inc, so it always has to run. resting = it stands still because the mainboard has turned it off.
-- B.main(fans) returns the pump and the most important fan, nil if there is none.

return function(H)
    local B = {}
    local main = {}                -- keys of the pump and the fan that were found by B.main()

    -- LibreHardwareMonitor only numbers the sensors of boards it does not know. "-" hides a sensor.
    local BOARDS = {
        ['Gigabyte Z790 AORUS ELITE AX'] = {
            temps = 'System 1|Chipset|-|PCIe slot|VRM|System 2',
            fans = 'CPU Fan|SYS Fan|SYS Fan 2|SYS Fan 3|Pump|CPU OPT Fan',
        },
    }

    -- Beginning of names whose sensor is a part of the board. The CPU is left out, it has better sensors of its own.
    local PARTS = { 'System', 'Motherboard', 'PCH', 'Chipset', 'VRM', 'VSoC', 'MOS', 'PCI', 'M%.?2', 'VREG', 'Northbridge', 'Southbridge' }

    -- "a|b||c" -> { 'a', 'b', false, 'c' }
    local function list(text)
        local parts = {}
        if text == '' then return parts end
        for part in (text .. '|'):gmatch('([^|]*)|') do
            local name = part:match('^%s*(.-)%s*$')
            parts[#parts + 1] = name ~= '' and name
        end
        return parts
    end

    local function limitsOf(name)
        if name:find('^System%s?#?%d') then return 'System' end
        for _, part in ipairs(PARTS) do
            if name:find('^' .. part) then return 'Board' end
        end
    end

    function B.read()
        local temps, fans, chips, known = {}, {}, 0, {}
        local tempNames, fanNames = list(H.var('BoardTempNames')), list(H.var('BoardFanNames'))
        H.hardware('^/motherboard', function(_, name) known = BOARDS[name] or known end)
        local knownTemps, knownFans = list(known.temps or ''), list(known.fans or '')

        H.hardware('^/lpc/', function(_, _, sensors)
            chips = chips + 1
            local first, control = chips == 1, {}
            local prefix = 'board' .. (first and '' or chips .. '-')
            for _, s in ipairs(sensors) do
                local number = s.id:match('/control/(%d+)$')
                if number then control[number] = s.value end
            end
            for _, s in ipairs(sensors) do
                local kind, digits = s.id:match('/(%a+)/(%d+)$')
                local number = (tonumber(digits) or 0) + 1
                -- The names are the ones of the first chip, large boards have a second one
                if kind == 'temperature' then
                    local own = first and tempNames[number]
                    local name = own or first and s.name:find('^Temperature #%d+$') and knownTemps[number] or s.name
                    -- An unused connection shows nonsense like -55 or 127
                    if name ~= '-' and s.value > 0 and s.value < 120 and (own or not name:find('^CPU')) then
                        temps[#temps + 1] = { key = prefix .. digits, name = name, value = s.value, limits = limitsOf(name) or own and 'Board' }
                    end
                elseif kind == 'fan' then
                    local name = first and (fanNames[number] or s.name:find('^Fan #%d+$') and knownFans[number]) or s.name
                    local pump, expected = s.id == H.var('LHM-MOBO-PUMP-Fan'), s.id == H.var('LHM-MOBO-SYS1-Fan')
                    if name ~= '-' then
                        if pump and not name:find('Pump') then name = 'Pump' end
                        fans[#fans + 1] = {
                            key = prefix .. digits, rpm = s.value, expected = pump or expected, main = expected,
                            -- "System Fan #5 / Pump" is a connection for both, mostly used by a fan
                            pump = pump or H.var('LHM-MOBO-PUMP-Fan') == '' and name:find('Pump') ~= nil and not name:find('/ Pump'),
                            name = name:gsub('%s*/ Pump$', ''):gsub('^System Fan', 'SYS Fan'):gsub('Optional', 'OPT'),
                            resting = s.value == 0 and control[digits] == 0,
                        }
                    end
                end
            end
        end)
        return temps, fans
    end

    -- The ones set in Variables.inc, otherwise the first pump and the CPU fan or the first other fan that runs.
    -- Once found they stay the same, so that a fan that stops is shown with 0 rpm.
    function B.main(fans)
        local function find(kind, tests)
            for _, test in ipairs(tests) do
                for _, fan in ipairs(fans) do
                    if test(fan) then
                        main[kind] = fan.key
                        return fan
                    end
                end
            end
        end
        local function same(kind) return function(fan) return fan.key == main[kind] end end
        return find('pump', { function(f) return f.pump and f.expected end, same('pump'), function(f) return f.pump and f.rpm > 0 end }),
            find('fan', { function(f) return f.main end, same('fan'),
                function(f) return not f.pump and f.rpm > 0 and f.name:find('^CPU') end, function(f) return not f.pump and f.rpm > 0 end })
    end

    return B
end

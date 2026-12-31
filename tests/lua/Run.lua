-- Runs the tests: checks the syntax of all scripts, then calls every *.test.lua file with T.
-- Writes "ok <test>" or "FAIL <test>: <reason>" into Results.txt and DONE in the last line, then ends Rainmeter.
--
-- T.test(name, function) = one test, an error in it is a failure
-- T.equal(actual, expected, what)
-- T.skin(options)        = a skin that only remembers what a script does, see Skin.lua
-- T.load(path, skin)     = runs a script of FrostDash with this skin: its global functions, its return value
-- T.receive(skin, script) = passes the last values the skin has sent on to the script of its details window
-- T.data                 = answers of the services, see Data.lua

local folder, root             -- SKIN is not available before Initialize()
local results = {}

local function lines(name)
    local list = {}
    for line in io.lines(folder .. name) do list[#list + 1] = line end
    return list
end

-- Rainmeter removes the BOM of a script itself
local function compile(path)
    local file = assert(io.open(path, 'rb'))
    local text = file:read('*a'):gsub('^\239\187\191', '')
    file:close()
    return loadstring(text, '@' .. path:match('[^\\]*$'))
end

local function show(value)
    if type(value) == 'string' then return '"' .. value .. '"' end
    return tostring(value)
end

local T = {}

function T.test(name, run)
    for _, file in ipairs({ 'UserSettings.inc', 'CPUdash\\Cores.txt' }) do os.remove(T.work .. file) end
    local ok, message = pcall(run)
    message = tostring(message):gsub('%s*\n%s*', ' ')
    results[#results + 1] = ok and 'ok ' .. name or 'FAIL ' .. name .. ': ' .. message
end

function T.equal(actual, expected, what)
    if actual ~= expected then
        error((what and what .. ' ' or '') .. 'is ' .. show(actual) .. ' instead of ' .. show(expected), 2)
    end
end

function T.load(path, skin)
    local env = setmetatable({ SKIN = skin, SELF = skin.self }, { __index = _G })
    env.print = function(text) skin.log[#skin.log + 1] = tostring(text) end
    env.os = setmetatable({
        time = function(date) return date and os.time(date) or skin.now end,
        date = function(format, time) return os.date(format, time or skin.now) end,
    }, { __index = os })
    env.dofile = function(name)
        -- ROOTCONFIGPATH is the folder for the files the scripts write, the scripts themselves are not there
        if name:sub(1, #T.work) == T.work then name = root .. name:sub(#T.work + 1) end
        return setfenv(assert(compile(name)), env)()
    end
    return env, env.dofile(root .. path)
end

function T.receive(skin, script)
    for i = #skin.bangs, 1, -1 do
        local code = skin.bangs[i]:match('^!CommandMeasure measureDetails (Receive%(.*%)) ')
        if code then return setfenv(assert(loadstring(code)), script)() end
    end
    error('Nothing was sent', 2)
end

function T.write(name, text)
    local file = assert(io.open(T.work .. name, 'w'))
    file:write(text)
    file:close()
end

function T.read(name)
    local file = io.open(T.work .. name, 'r')
    if not file then return nil end
    local text = file:read('*a')
    file:close()
    return text
end

local function run()
    for _, path in ipairs(lines('Scripts.txt')) do T.test('Syntax of ' .. path, function() assert(compile(root .. path)) end) end
    T.skin = assert(compile(folder .. 'Skin.lua'))()(T)
    T.data = assert(compile(folder .. 'Data.lua'))()
    for _, name in ipairs(lines('Tests.txt')) do assert(compile(folder .. name))()(T) end
end

function Initialize()
    folder, root = SKIN:GetVariable('CURRENTPATH'), SKIN:GetVariable('SKINSPATH') .. 'FrostDash\\'
    T.root, T.work = root, folder .. 'Work\\'
end

function Update()
    local ok, message = pcall(run)
    if not ok then results[#results + 1] = 'FAIL The tests stopped: ' .. tostring(message) end
    results[#results + 1] = 'DONE'
    local file = io.open(folder .. 'Results.txt', 'w')
    file:write(table.concat(results, '\n'))
    file:close()
    SKIN:Bang('!Quit')
end

-- @Resources\UserSettings.lua and @Resources\Parts\Parts.lua
return function(T)
    local function load(path)
        local skin = T.skin({ measures = { measureSnap = {} } })
        local _, module = T.load(path, skin)
        return module(skin), skin
    end

    T.test('Settings: values are saved, changed and removed', function()
        local U = load('@Resources\\UserSettings.lua')
        U.save({ SkinUpdate = 1000, GraphStyle = 'Bars', ['LHM-Test-Id'] = '/lpc/x/0' })
        U.save({ SkinUpdate = 3000, GraphStyle = false })
        local values = U.read()
        T.equal(values.SkinUpdate, '3000', 'SkinUpdate')
        T.equal(values.GraphStyle, nil, 'GraphStyle')
        T.equal(values['LHM-Test-Id'], '/lpc/x/0', 'LHM-Test-Id')
    end)

    T.test('Settings: a value of another skin stays', function()
        local U, other = load('@Resources\\UserSettings.lua'), load('@Resources\\UserSettings.lua')
        U.read()
        other.save({ WeatherPlace = 'M\195\188nchen' })
        U.save({ Snap = 0 })
        T.equal(U.read().WeatherPlace, 'M\195\188nchen', 'WeatherPlace')
    end)

    T.test('Settings: nothing is lost if the file cannot be read', function()
        local skin = T.skin({})
        local env, module = T.load('@Resources\\UserSettings.lua', skin)
        local U, locked = module(skin), false
        env.io = setmetatable({ open = function(name, mode)
            if locked and mode == 'r' then return nil, name .. ': Permission denied', 13 end
            return io.open(name, mode)
        end }, { __index = io })
        U.save({ Snap = 0, SkinUpdate = 1000 })
        U.read()
        locked = true
        U.save({ SkinUpdate = 3000 })
        T.equal(#skin.log, 1, 'Messages')
        T.equal(U.read().Snap, '0', 'Snap while the file is locked')
        locked = false
        T.equal(U.read().Snap .. ' ' .. U.read().SkinUpdate, '0 1000', 'Values in the file')
    end)

    T.test('Settings: BackgroundStyle is above DetailsBackgroundStyle', function()
        local U = load('@Resources\\UserSettings.lua')
        U.save({ DetailsBackgroundStyle = '#BackgroundStyle#', BackgroundStyle = 'Solid' })
        local text = T.read('UserSettings.inc')
        assert(text:find('\nBackgroundStyle=', 1, true) < text:find('\nDetailsBackgroundStyle=', 1, true), 'wrong order')
        assert(text:find('\n[Variables]\n', 1, true), 'the section [Variables] is missing')
    end)

    T.test('Parts: hidden parts are saved, visible ones are removed', function()
        local P = load('@Resources\\Parts\\Parts.lua')
        T.equal(P.shown('CPUShowTop'), true, 'at the start')
        P.toggle('CPUShowTop')
        T.equal(P.shown('CPUShowTop'), false, 'after the first click')
        assert(T.read('UserSettings.inc'):find('\nCPUShowTop=0\n', 1, true), 'CPUShowTop=0 is not in the file')
        P.toggle('CPUShowTop')
        T.equal(P.shown('CPUShowTop'), true, 'after the second click')
        T.equal(T.read('UserSettings.inc'):find('CPUShowTop', 1, true), nil, 'CPUShowTop in the file')
    end)
end

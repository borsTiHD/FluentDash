-- Settings\Version.lua
return function(T)
    local function load()
        local _, V = T.load('Settings\\Version.lua', T.skin({}))
        return V
    end

    T.test('Version: read from the metadata of a skin', function()
        local V = load()
        local function installed(value) return V.installed('[Metadata]\nName=FrostDash\nVersion=' .. value .. '\nLicense= X\n') end
        T.equal(installed(' 2.0.0'), '2.0.0', 'Release')
        T.equal(installed('2.10.3'), '2.10.3', 'Release without a space')
        T.equal(installed(' 2.1.0-beta.1'), '2.1.0-beta.1', 'Pre-release')
        T.equal(installed(' 1.0'), nil, 'Working copy')
        T.equal(installed(''), nil, 'Empty version')
        T.equal(V.installed('[Metadata]\n'), nil, 'No version')
    end)

    T.test('Version: the skins of the repository have none', function()
        local file = io.open(T.root .. 'Settings\\Settings.ini', 'r')
        local text = file:read('*a')
        file:close()
        T.equal(load().installed(text), nil, 'Settings.ini')
    end)

    T.test('Version: read from the answer of GitHub', function()
        local V = load()
        T.equal(V.latest(T.data.release), '2.1.0', 'Release')
        T.equal(V.latest((T.data.release:gsub('":', '": '))), '2.1.0', 'Release with spaces')
        T.equal(V.latest(T.data.releaseLimit), nil, 'Too many requests')
        T.equal(V.latest(''), nil, 'No answer')
    end)

    T.test('Version: only a higher one is an update', function()
        local V = load()
        for _, case in ipairs({
            { '2.0.1', '2.0.0', true }, { '2.1.0', '2.0.9', true }, { '3.0.0', '2.9.9', true }, { '2.10.0', '2.9.0', true },
            { '2.0.0', '2.0.0', false }, { '2.0.0', '2.0.1', false }, { '1.9.9', '2.0.0', false }, { '2.9.0', '2.10.0', false },
            { '2.1.0', '2.1.0-beta.1', true }, { '2.0.0', '2.1.0-beta.1', false },
        }) do
            T.equal(V.newer(case[1], case[2]), case[3], case[1] .. ' after ' .. case[2])
        end
    end)
end

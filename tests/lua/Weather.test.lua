-- WEATHERdash\Weather.lua
return function(T)
    local PLACE = '[Variables]\nWeatherPlace=K\195\182ln\nWeatherLatitude=50.94\nWeatherLongitude=6.96\n'
    local NOW = os.time({ year = 2026, month = 12, day = 31, hour = 14 })

    -- answers = texts of the measures, input = text in the search field
    local function start(options)
        local measures = { measureForecast = {}, measurePlaces = {}, measurePostcode = {} }
        local skin = T.skin({ now = NOW, measures = measures, texts = { ['[$Input]'] = options.input },
            variables = { WeatherUnit = options.unit or 'C', WeatherPlaceLanguage = 'de' } })
        if options.place then T.write('UserSettings.inc', PLACE) end
        local script = T.load('WEATHERdash\\Weather.lua', skin)
        script.Update()
        return skin, script, measures
    end

    local function forecast(json, unit)
        local skin, script, measures = start({ place = true, unit = unit })
        measures.measureForecast.text = json
        script.ReadForecast()
        return skin, script
    end

    T.test('Weather: the saved place is asked', function()
        local skin = start({ place = true })
        local url = skin.option('measureForecast', 'URL')
        assert(url:find('latitude=50.94&longitude=6.96&', 1, true), url)
        assert(not url:find('fahrenheit', 1, true), url)
        T.equal(skin.option('Place', 'Text'), 'K\195\182ln', 'Place')
        assert(start({ place = true, unit = 'F' }).option('measureForecast', 'URL'):find('temperature_unit=fahrenheit', 1, true), 'no Fahrenheit')
    end)

    T.test('Weather: the search opens without a place', function()
        local skin = start({})
        T.equal(skin.visible.Search, true, 'Search')
        T.equal(skin.visible.Forecast, false, 'Forecast')
        T.equal(skin.option('measureForecast', 'URL'), nil, 'Download')
    end)

    T.test('Weather: current values', function()
        local skin = forecast(T.data.forecast(61, 1, 4.5))
        T.equal(skin.option('Temperature', 'Text'), '5\194\176', 'Temperature')
        T.equal(skin.option('Condition', 'Text'), 'Light rain', 'Condition')
        T.equal(skin.option('FeelsLike', 'Text'), 'Feels like -5\194\176', 'Feels like')
        T.equal(skin.option('Icon', 'SVGImage'), 'Icons\\rain.svg', 'Icon')
        T.equal(skin.option('Icon', 'ToolTipText'), 'Humidity: 81 %#CRLF#Wind: 12 km/h, gusts 31 km/h#CRLF#Sun: 08:17 to 16:02', 'Tooltip')
        T.equal(skin.visible.Forecast, true, 'Forecast')
    end)

    T.test('Weather: day, night and unknown codes', function()
        T.equal(forecast(T.data.forecast(0, 1, 1)).option('Icon', 'SVGImage'), 'Icons\\clear-day.svg', 'Day')
        T.equal(forecast(T.data.forecast(0, 0, 1)).option('Icon', 'SVGImage'), 'Icons\\clear-night.svg', 'Night')
        T.equal(forecast(T.data.forecast(42, 1, 1)).option('Condition', 'Text'), 'Unknown', 'Unknown code')
    end)

    T.test('Weather: every code has an icon', function()
        for code = 0, 99 do
            local name = forecast(T.data.forecast(code, code % 2, 1)).option('Icon', 'SVGImage')
            local file = io.open(T.root .. 'WEATHERdash\\' .. name, 'r')
            assert(file, name .. ' does not exist')
            file:close()
        end
    end)

    T.test('Weather: days, hours and missing values', function()
        local skin = forecast(T.data.forecast(61, 1, 4.5))
        T.equal(skin.option('DayName1', 'Text'), 'Today', 'Day 1')
        T.equal(skin.option('DayName2', 'Text'), 'Fri', 'Day 2')
        T.equal(skin.option('DayName7', 'Text'), 'Wed', 'Day 7')
        T.equal(skin.option('DayMax1', 'Text'), '6\194\176', 'Highest of day 1')
        T.equal(skin.option('DayMin1', 'Text'), '-1\194\176', 'Lowest of day 1')
        T.equal(skin.option('DayMax7', 'Text'), '-', 'Missing value')
        T.equal(skin.option('DayMin7', 'Text'), '1\194\176', 'Value next to a missing one')
        T.equal(skin.option('Hour1', 'Text'), 'Now  5\194\176', 'First hour')
        T.equal(skin.option('Hour2', 'Text'), '20:00  -', 'Hour without a value')
        T.equal(skin.option('Rain', 'Shape'), 'Rectangle 0,0,11,48 | Extend Look', 'Rain 100 %')
        T.equal(skin.option('Rain', 'Shape2'), 'Rectangle 13,48,11,0 | Extend Look', 'Rain without a value')
    end)

    T.test('Weather: errors keep the old values', function()
        local skin, script, measures = start({ place = true })
        measures.measureForecast.text = '{"error":true,"reason":"x"}'
        script.ReadForecast()
        T.equal(skin.option('Condition', 'Text'), 'No connection', 'Without values')
        measures.measureForecast.text = T.data.forecast(3, 1, 1)
        script.ReadForecast()
        script.Failed()
        T.equal(skin.option('Condition', 'Text'), 'Overcast', 'With values')
        skin.now = NOW + 2 * 3600
        script.Update()
        T.equal(skin.option('FeelsLike', 'Text'), 'As of 14:00', 'Old values')
    end)

    T.test('Weather: next download after 15 minutes', function()
        local skin, script = forecast(T.data.forecast(3, 1, 1))
        local function downloads()
            local count = 0
            for _, bang in ipairs(skin.bangs) do if bang == '!WebParser:Refetch measureForecast' then count = count + 1 end end
            return count
        end
        skin.now = NOW + 14 * 60
        script.Update()
        T.equal(downloads(), 1, 'Downloads after 14 minutes')
        skin.now = NOW + 15 * 60
        script.Update()
        T.equal(downloads(), 2, 'Downloads after 15 minutes')
    end)

    -- Search
    local function search(input, postcode)
        local skin, script, measures = start({ input = input })
        script.Search()
        if postcode then
            measures.measurePostcode.text = postcode
            script.ReadPostcode()
        end
        return skin, script, measures
    end

    T.test('Search: name of a place', function()
        local skin, script, measures = search('  Bad K\195\182nig ')
        assert(skin.option('measurePlaces', 'URL'):find('?name=Bad%20K%C3%B6nig&language=de&count=5', 1, true), skin.option('measurePlaces', 'URL'))
        measures.measurePlaces.text = T.data.places
        script.ReadPlaces()
        T.equal(skin.option('RowName2', 'Text'), 'Bonn', 'Name')
        T.equal(skin.option('RowRegion2', 'Text'), 'Bonn, Nordrhein-Westfalen, DE', 'Region')
        T.equal(skin.option('RowRegion3', 'Text'), 'Bayern, DE', 'Region without a repetition')
        T.equal(skin.visible.Row3, true, 'Row 3')
        T.equal(skin.visible.Row4, false, 'Row 4')
        measures.measurePlaces.text = '{"generationtime_ms":0.5}'
        script.ReadPlaces()
        T.equal(skin.option('SearchState', 'Text'), 'Nothing found', 'State')
    end)

    T.test('Search: one letter is not enough', function()
        T.equal(search('B').option('measurePlaces', 'URL'), nil, 'Download')
    end)

    T.test('Search: postal code without parts of the city', function()
        local skin = search('20095', T.data.postcodes.normal)
        T.equal(skin.option('measurePostcode', 'URL'), 'https://api.zippopotam.us/de/20095', 'Address')
        T.equal(skin.option('RowName1', 'Text'), 'Hamburg', 'Name')
        T.equal(skin.visible.Row2, false, 'Row 2')
    end)

    T.test('Search: postal code with shifted coordinates', function()
        local skin, script, measures = search('53111', T.data.postcodes.shifted)
        assert(skin.option('measurePlaces', 'URL'):find('?name=Bonn&language=de&count=20&countryCode=DE', 1, true), 'Bonn is not searched')
        measures.measurePlaces.text = T.data.places
        script.ReadPlaces()
        T.equal(skin.option('RowRegion1', 'Text'), 'Bonn, Nordrhein-Westfalen, DE', 'Region')
        T.equal(skin.visible.Row2, false, 'Row 2')
    end)

    T.test('Search: unknown postal codes go to Open-Meteo', function()
        local skin = search('99999', T.data.postcodes.empty)
        assert(skin.option('measurePlaces', 'URL'):find('?name=99999&', 1, true), 'not searched')
    end)

    T.test('Search: the chosen place is saved', function()
        local skin, script, measures = search('M\195\188nchen')
        measures.measurePlaces.text = T.data.places
        script.ReadPlaces()
        script.Choose(3)
        local text = T.read('UserSettings.inc')
        assert(text:find('\nWeatherPlace=M\195\188nchen\n', 1, true) and text:find('\nWeatherLatitude=48.14\n', 1, true)
            and text:find('\nWeatherLongitude=11.58\n', 1, true), text)
        assert(skin.option('measureForecast', 'URL'):find('latitude=48.14&longitude=11.58', 1, true), 'wrong download')
        T.equal(skin.visible.Search, false, 'Search')
    end)
end

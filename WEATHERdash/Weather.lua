-- Weather of one place from Open-Meteo.com. This file has a UTF-8 BOM, so that Rainmeter treats it as Unicode (umlauts, °).

local FORECAST = 'https://api.open-meteo.com/v1/forecast'
local SEARCH = 'https://geocoding-api.open-meteo.com/v1/search'
local POSTCODE = 'https://api.zippopotam.us/de/'  -- Open-Meteo knows only a few German postal codes

local INTERVAL = 15 * 60       -- seconds between two downloads
local RETRY = 60               -- after an error
local OLD = 60 * 60            -- older values are marked with their time

local HOURS, DAYS, ROWS = 24, 7, 5
local WIDTH, HEIGHT = 320, 48  -- size of the graph
local MIN_RANGE = 6            -- degrees, a constant temperature should look constant
local NAMES = { 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat' }

-- WMO weather codes: text and icon (names with a * have a version for day and night)
local CODES = {
    [0] = { 'Clear', 'clear*' }, [1] = { 'Mostly clear', 'partly*' }, [2] = { 'Partly cloudy', 'partly*' }, [3] = { 'Overcast', 'cloudy' },
    [45] = { 'Fog', 'fog' }, [48] = { 'Freezing fog', 'fog' },
    [51] = { 'Light drizzle', 'drizzle' }, [53] = { 'Drizzle', 'drizzle' }, [55] = { 'Heavy drizzle', 'drizzle' },
    [56] = { 'Freezing drizzle', 'sleet' }, [57] = { 'Freezing drizzle', 'sleet' },
    [61] = { 'Light rain', 'rain' }, [63] = { 'Rain', 'rain' }, [65] = { 'Heavy rain', 'rain' },
    [66] = { 'Freezing rain', 'sleet' }, [67] = { 'Freezing rain', 'sleet' },
    [71] = { 'Light snow', 'snow' }, [73] = { 'Snow', 'snow' }, [75] = { 'Heavy snow', 'snow' }, [77] = { 'Snow grains', 'snow' },
    [80] = { 'Light showers', 'rain' }, [81] = { 'Showers', 'rain' }, [82] = { 'Heavy showers', 'rain' },
    [85] = { 'Snow showers', 'snow' }, [86] = { 'Heavy snow showers', 'snow' },
    [95] = { 'Thunderstorm', 'thunder' }, [96] = { 'Storm with hail', 'thunder' }, [99] = { 'Storm with hail', 'thunder' },
}

local U                        -- reads and writes UserSettings.inc
local place                    -- { name, latitude, longitude }
local places = {}              -- results of the search
local nextDownload = 0
local lastSuccess              -- time of the displayed values
local feelsLike = ''
local searching = false
local postcode                 -- German postal code that is being looked up
local nearLatitude             -- only the first place close to it is a result
local showPage                 -- function, see below
local started = false

local function set(meter, option, value)
    SKIN:Bang('!SetOption', meter, option, value)
end

local function redraw()
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

local function show(group, visible)
    SKIN:Bang(visible and '!ShowMeterGroup' or '!HideMeterGroup', group)
end

local function round(number)
    return math.floor(number + 0.5)
end

local function degrees(number)
    return number and round(number) .. '°' or '-'
end

local function encode(text)
    return (text:gsub('[^%w]', function(char) return string.format('%%%02X', char:byte()) end))
end

-- Starts a download, FinishAction calls the function that reads the answer
local function download(measure, url)
    set(measure, 'URL', url)
    SKIN:Bang('!EnableMeasure', measure)
    SKIN:Bang('!WebParser:Refetch', measure)
    SKIN:Bang('!UpdateMeasure', measure)
end

local function answer(measure)
    return SKIN:GetMeasure(measure):GetStringValue()
end

---------------------------------------------------------------------------------------------------- Forecast

local function requestForecast()
    nextDownload = os.time() + RETRY
    local url = string.format('%s?latitude=%s&longitude=%s&timezone=auto&forecast_days=%d&forecast_hours=%d', FORECAST, place.latitude, place.longitude, DAYS, HOURS)
        .. '&current=temperature_2m,apparent_temperature,relative_humidity_2m,is_day,weather_code,wind_speed_10m,wind_gusts_10m'
        .. '&hourly=temperature_2m,precipitation_probability'
        .. '&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset'
    if SKIN:GetVariable('WeatherUnit') == 'F' then url = url .. '&temperature_unit=fahrenheit&wind_speed_unit=mph' end
    download('measureForecast', url)
end

-- Values of a list in the JSON text, null stays empty
local function list(json, name)
    local result, i = {}, 0
    for item in ((json:match('"' .. name .. '":(%b[])') or '[]'):sub(2, -2)):gmatch('[^,]+') do
        i = i + 1
        result[i] = tonumber(item) or item:match('^"(.*)"$')
    end
    return result
end

local function look(code, isDay)
    local entry = CODES[code] or { 'Unknown', 'cloudy' }
    return entry[1], SKIN:GetVariable('CURRENTPATH') .. 'Icons\\' .. entry[2]:gsub('%*', isDay and '-day' or '-night') .. '.svg'
end

local function showRain(chances)
    local column = WIDTH / HOURS
    for i = 1, HOURS do
        local height = round((chances[i] or 0) / 100 * HEIGHT)
        local left = math.floor((i - 1) * column)
        set('Rain', i == 1 and 'Shape' or 'Shape' .. i,
            string.format('Rectangle %d,%d,%d,%d | Extend Look', left, HEIGHT - height, math.floor(i * column) - left - 2, height))
    end
end

-- Smooth line through all hours (Catmull-Rom)
local function showCurve(temperatures)
    local points, low, high = {}, math.huge, -math.huge
    for i = 1, HOURS do
        local value = temperatures[i]
        if value then low, high = math.min(low, value), math.max(high, value) end
    end
    if low > high then return end
    local range = math.max(high - low, MIN_RANGE)
    local base = (low + high - range) / 2
    for i = 1, HOURS do
        if temperatures[i] then
            points[#points + 1] = { x = (i - 1) / (HOURS - 1) * WIDTH, y = HEIGHT - 6 - (temperatures[i] - base) / range * (HEIGHT - 12) }
        end
    end
    if #points < 2 then return end
    local path = {}
    for i = 1, #points - 1 do
        local a, b, c, d = points[i - 1] or points[i], points[i], points[i + 1], points[i + 2] or points[i + 1]
        path[i] = string.format('CurveTo %.1f,%.1f,%.1f,%.1f,%.1f,%.1f', c.x, c.y,
            b.x + (c.x - a.x) / 6, b.y + (c.y - a.y) / 6, c.x - (d.x - b.x) / 6, c.y - (d.y - b.y) / 6)
    end
    local curve = table.concat(path, ' | ')
    local first, last = points[1], points[#points]
    set('Curve', 'Line', string.format('%.1f,%.1f | %s | ClosePath 0', first.x, first.y, curve))
    set('Area', 'Area', string.format('%.1f,%d | LineTo %.1f,%.1f | %s | LineTo %.1f,%d | ClosePath 1', first.x, HEIGHT, first.x, first.y, curve, last.x, HEIGHT))
end

local function showState()
    if lastSuccess and os.time() - lastSuccess > OLD then
        set('FeelsLike', 'Text', 'As of ' .. os.date('%H:%M', lastSuccess))
    else
        set('FeelsLike', 'Text', feelsLike)
    end
end

function ReadForecast()
    if not place then return end
    local json = answer('measureForecast')
    local current, hourly, daily = json:match('"current":(%b{})'), json:match('"hourly":(%b{})'), json:match('"daily":(%b{})')
    if not (current and hourly and daily) then return Failed() end
    local function value(name) return tonumber(current:match('"' .. name .. '":([%-%d%.]+)')) end

    local isDay = value('is_day') ~= 0
    local text, icon = look(value('weather_code'), isDay)
    set('Icon', 'SVGImage', icon)
    set('Temperature', 'Text', degrees(value('temperature_2m')))
    set('Condition', 'Text', text)
    feelsLike = 'Feels like ' .. degrees(value('apparent_temperature'))

    local sunrise, sunset = list(daily, 'sunrise')[1], list(daily, 'sunset')[1]
    local speed = SKIN:GetVariable('WeatherUnit') == 'F' and ' mph' or ' km/h'
    set('Icon', 'ToolTipText', 'Humidity: ' .. (value('relative_humidity_2m') or '-') .. ' %#CRLF#Wind: ' .. round(value('wind_speed_10m') or 0) .. speed
        .. ', gusts ' .. round(value('wind_gusts_10m') or 0) .. speed
        .. '#CRLF#Sun: ' .. (sunrise or ''):sub(-5) .. ' to ' .. (sunset or ''):sub(-5))

    local temperatures, times = list(hourly, 'temperature_2m'), list(hourly, 'time')
    temperatures[1] = value('temperature_2m') or temperatures[1]
    showRain(list(hourly, 'precipitation_probability'))
    showCurve(temperatures)
    for i = 1, 4 do
        local hour = (i - 1) * HOURS / 4 + 1
        set('Hour' .. i, 'Text', (i == 1 and 'Now' or (times[hour] or ''):sub(-5)) .. '  ' .. degrees(temperatures[hour]))
    end

    local dates, codes = list(daily, 'time'), list(daily, 'weather_code')
    local highs, lows = list(daily, 'temperature_2m_max'), list(daily, 'temperature_2m_min')
    for i = 1, DAYS do
        local year, month, day = (dates[i] or ''):match('(%d+)-(%d+)-(%d+)')
        local weekday = year and os.date('*t', os.time({ year = year, month = month, day = day, hour = 12 })).wday
        local _, dayIcon = look(codes[i], true)
        set('DayName' .. i, 'Text', i == 1 and 'Today' or NAMES[weekday] or '')
        set('DayIcon' .. i, 'SVGImage', dayIcon)
        set('DayMax' .. i, 'Text', degrees(highs[i]))
        set('DayMin' .. i, 'Text', degrees(lows[i]))
    end

    lastSuccess = os.time()
    nextDownload = lastSuccess + INTERVAL
    showState()
    showPage()
end

-- The old values stay visible, showState() marks them after a while
function Failed()
    nextDownload = os.time() + RETRY
    if not lastSuccess then
        set('Condition', 'Text', 'No connection')
        redraw()
    end
end

---------------------------------------------------------------------------------------------------- Place

local function loadPlace()
    U = dofile(SKIN:GetVariable('@') .. 'UserSettings.lua')(SKIN)
    local values = U.read()
    local name, latitude, longitude = values.WeatherPlace, tonumber(values.WeatherLatitude), tonumber(values.WeatherLongitude)
    if name and latitude and longitude then place = { name = name, latitude = latitude, longitude = longitude } end
end

local function showRows()
    for i = 1, ROWS do
        local found = places[i]
        local visible = found and searching
        for _, name in ipairs({ 'Row', 'RowName', 'RowRegion' }) do
            SKIN:Bang(visible and '!ShowMeter' or '!HideMeter', name .. i)
            -- Hidden rows go to the top, otherwise they would keep the skin large
            set(name .. i, 'Y', visible and 60 + i * 30 + (name == 'Row' and 0 or 13) or 0)
        end
        if found then
            set('RowName' .. i, 'Text', found.name)
            set('RowRegion' .. i, 'Text', found.region)
        end
    end
end

-- The hidden parts are in the group Forecast, too. The search needs the full height.
local function arrange()
    SKIN:Bang('!CommandMeasure', 'measureParts', searching and 'Full(true)' or 'Full(false)')
end

function showPage()
    show('Weather', not searching)
    show('Forecast', not searching and lastSuccess ~= nil)
    show('Search', searching)
    set('SearchState', 'Y', searching and 94 or 0)
    if not place then SKIN:Bang('!HideMeter', 'SearchBack') end
    showRows()
    arrange()
    redraw()
end

-- A part of the skin was shown or hidden, see OnToggle
function ShowPage() showPage() end

-- focus: start writing at once, not when Rainmeter starts because that would take the focus from another window
function OpenSearch(focus)
    searching, places = true, {}
    set('SearchState', 'Text', '')
    showPage()
    SKIN:Bang('!TextEdit:Clear', 'SearchInput')
    if focus then SKIN:Bang('!TextEdit:Focus', 'SearchInput') end
end

function CloseSearch()
    if not place then return end
    searching = false
    SKIN:Bang('!TextEdit:Dismiss')
    showPage()
end

local function requestPlaces(text, options)
    download('measurePlaces', string.format('%s?name=%s&language=%s%s', SEARCH, encode(text), SKIN:GetVariable('WeatherPlaceLanguage', 'en'), options))
end

-- Enter in the text field
function Search()
    local text = SKIN:ReplaceVariables('[$Input]'):match('^%s*(.-)%s*$')
    if #text < 2 then return end
    places, nearLatitude = {}, nil
    postcode = text:match('^%d%d%d%d%d$')
    set('SearchState', 'Text', 'Searching')
    showPage()
    if postcode then
        download('measurePostcode', POSTCODE .. postcode)
    else
        requestPlaces(text, '&count=' .. ROWS)
    end
end

-- Not a German postal code or no answer: Open-Meteo knows some of other countries
function PostcodeFailed()
    if not (searching and postcode) then return end
    requestPlaces(postcode, '&count=' .. ROWS)
    postcode = nil
end

function ReadPostcode()
    if not (searching and postcode) then return end
    local all = {}
    for item in (answer('measurePostcode'):match('"places":%s*(%b[])') or ''):gmatch('%b{}') do
        local function value(name) return item:match('"' .. name .. '":%s*"(.-)"') end
        local name, latitude, longitude = value('place name'), tonumber(value('latitude')), tonumber(value('longitude'))
        if name and latitude and longitude then
            all[#all + 1] = { name = name, region = (value('state') or '') .. ', DE', latitude = latitude, longitude = longitude }
        end
    end
    local shifted
    for _, found in ipairs(all) do
        -- "Hamburg" is enough, without "Hamburg Altstadt"
        local isPart = false
        for _, other in ipairs(all) do
            if found.name:sub(1, #other.name + 1) == other.name .. ' ' then isPart = true end
        end
        if not isPart then
            if found.latitude > 47 and found.latitude < 56 and found.longitude > 5 and found.longitude < 16 then
                if #places < ROWS then
                    found.latitude, found.longitude = string.format('%.2f', found.latitude), string.format('%.2f', found.longitude)
                    places[#places + 1] = found
                end
            elseif found.longitude > 47 and found.longitude < 56 then
                -- Many cities have the latitude in the field of the longitude, which is missing
                shifted = shifted or found
            end
        end
    end
    if #places > 0 then
        postcode = nil
        set('SearchState', 'Text', '')
        showPage()
    elseif shifted then
        postcode, nearLatitude = nil, shifted.longitude
        requestPlaces(shifted.name, '&count=20&countryCode=DE')
    else
        PostcodeFailed()
    end
end

function ReadPlaces()
    if not searching or postcode then return end
    places = {}
    for item in (answer('measurePlaces'):match('"results":(%b[])') or ''):gmatch('%b{}') do
        local function value(name) return item:match('"' .. name .. '":"(.-)"') end
        local name, latitude, longitude = value('name'), item:match('"latitude":([%-%d%.]+)'), item:match('"longitude":([%-%d%.]+)')
        local fits = not nearLatitude or (#places == 0 and latitude and math.abs(latitude - nearLatitude) < 0.1)
        if name and latitude and longitude and fits and #places < ROWS then
            local region = {}
            for _, part in ipairs({ value('admin3') or value('admin2') or '', value('admin1') or '', value('country_code') or '' }) do
                if part ~= '' and part ~= region[#region] then region[#region + 1] = part end
            end
            -- Two decimals (about one kilometer) are enough for the weather
            places[#places + 1] = { name = name, region = table.concat(region, ', '),
                latitude = string.format('%.2f', latitude), longitude = string.format('%.2f', longitude) }
        end
    end
    set('SearchState', 'Text', #places == 0 and 'Nothing found' or '')
    showPage()
end

function SearchFailed()
    set('SearchState', 'Text', 'No connection')
    redraw()
end

function Choose(row)
    if not places[row] then return end
    place = places[row]
    U.save({ WeatherPlace = place.name, WeatherLatitude = place.latitude, WeatherLongitude = place.longitude })
    lastSuccess, feelsLike = nil, ''
    set('Place', 'Text', place.name)
    set('Condition', 'Text', 'Loading')
    set('FeelsLike', 'Text', '')
    SKIN:Bang('!ShowMeter', 'SearchBack')
    CloseSearch()
    requestForecast()
end

----------------------------------------------------------------------------------------------------

-- The clock decides about the next download, so there are new values right after the PC wakes up
function Update()
    if not started then
        started = true
        loadPlace()
        if place then
            set('Place', 'Text', place.name)
            set('Condition', 'Text', 'Loading')
            showPage()
        else
            OpenSearch()
        end
    end
    if place and os.time() >= nextDownload then requestForecast() end
    if place then showState() end
end

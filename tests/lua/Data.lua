-- Answers of the services in the format of the real ones, with made-up values.

local D = {}

-- data.json of LibreHardwareMonitor. hardware: { name, id, icon, { sensor name, id, value }, ... }
function D.lhm(hardware)
    local list = {}
    for _, h in ipairs(hardware) do
        local sensors = {}
        for i = 4, #h do
            sensors[#sensors + 1] = string.format('{"id":9,"Text":"%s","Min":"0,0","Value":"%s","Max":"99,9","SensorId":"%s","Type":"x","RawMin":"0,0",'
                .. '"RawValue":"%s","RawMax":"99,9","ImageURL":"images/transparent.png","Children":[]}', h[i][1], h[i][3], h[i][2], h[i][3])
        end
        list[#list + 1] = string.format('{"id":2,"Text":"%s","Min":"","Value":"","Max":"","HardwareId":"%s","ImageURL":"images_icon/%s.png","Children":[%s]}',
            h[1], h[2], h[3], table.concat(sensors, ','))
    end
    return '{"id":0,"Text":"Sensor","Min":"Min","Value":"Value","Max":"Max","ImageURL":"","Children":[' .. table.concat(list, ',') .. ']}'
end

local function numbers(count, value)
    local list = {}
    for i = 1, count do list[i] = value(i) end
    return table.concat(list, ',')
end

-- Forecast of Open-Meteo, starts on Thursday, 31 December 2026 at 14:00
function D.forecast(code, isDay, temperature)
    return '{"latitude":52.52,"longitude":13.41,"timezone":"Europe/Berlin",'
        .. '"current_units":{"time":"iso8601","temperature_2m":"C"},'
        .. '"current":{"time":"2026-12-31T14:00","interval":900,"temperature_2m":' .. temperature .. ',"apparent_temperature":-4.6,'
        .. '"relative_humidity_2m":81,"is_day":' .. isDay .. ',"weather_code":' .. code .. ',"wind_speed_10m":12.4,"wind_gusts_10m":30.6},'
        .. '"hourly_units":{"time":"iso8601"},'
        .. '"hourly":{"time":[' .. numbers(24, function(i) return string.format('"2026-12-31T%02d:00"', (13 + i) % 24) end)
        .. '],"temperature_2m":[' .. numbers(24, function(i) return i == 7 and 'null' or 5 - i / 4 end)
        .. '],"precipitation_probability":[' .. numbers(24, function(i) return i == 1 and 100 or i == 2 and 'null' or 50 end) .. ']},'
        .. '"daily_units":{"time":"iso8601"},'
        .. '"daily":{"time":["2026-12-31","2027-01-01","2027-01-02","2027-01-03","2027-01-04","2027-01-05","2027-01-06"],'
        .. '"weather_code":[61,0,71,95,3,45,1],"temperature_2m_max":[5.5,4.4,-0.4,2,3,4,null],"temperature_2m_min":[-1.5,0,-3,-2,-1,0,1],'
        .. '"sunrise":["2026-12-31T08:17"],"sunset":["2026-12-31T16:02"]}}'
end

-- One place of Zippopotam. For many cities the latitude is in the field of the longitude and the longitude is missing, "shifted" below.
local function postcode(places)
    return '{"country": "Germany", "country abbreviation": "DE", "post code": "00000", "places": [' .. table.concat(places, ', ') .. ']}'
end
local function place(name, latitude, longitude)
    return string.format('{"place name": "%s", "longitude": "%s", "latitude": "%s", "state": "Land", "state abbreviation": "XX"}', name, longitude, latitude)
end
D.postcodes = {
    normal = postcode({ place('Hamburg Altstadt', '53.5500', '10.0000'), place('Hamburg', '53.5753', '10.0153') }),
    shifted = postcode({ place('Bonn', '05314', '50.7362') }),
    empty = '{}',
}

-- Search of Open-Meteo
D.places = '{"results":['
    .. '{"id":1,"name":"Bonn","latitude":46.93,"longitude":7.45,"country_code":"CH","admin1":"Bern"},'
    .. '{"id":2,"name":"Bonn","latitude":50.73438,"longitude":7.09549,"country_code":"DE","admin1":"Nordrhein-Westfalen","admin3":"Bonn"},'
    .. '{"id":3,"name":"M\195\188nchen","latitude":48.13743,"longitude":11.57549,"country_code":"DE","admin1":"Bayern","admin2":"Bayern"}],"generationtime_ms":0.5}'

-- Latest release of GitHub, the notes of a release can have any text
D.release = '{"url":"https://api.github.com/repos/x/y/releases/1","html_url":"https://github.com/x/y/releases/tag/v2.1.0",'
    .. '"author":{"login":"x"},"body":"Notes with \\"tag_name\\":\\"v9.9.9\\"","tag_name":"v2.1.0","target_commitish":"main",'
    .. '"name":"FrostDash 2.1.0","draft":false,"prerelease":false,"assets":[{"name":"FrostDash_2.1.0.rmskin"}]}'
D.releaseLimit = '{"message":"API rate limit exceeded for 0.0.0.0.","documentation_url":"https://docs.github.com/rest"}'

return D

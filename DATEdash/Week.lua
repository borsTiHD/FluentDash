-- Fills the week of DATEdash (Monday to Sunday). Everything is only written when the day changes.

local NAMES = { 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun' }
local DARK = '20,20,20'        -- text on the bright background of the current day

local shown                    -- day that is displayed

-- Noon of a day, os.time accepts days outside of the month. Noon does not care about daylight saving time.
local function day(now, offset)
    return os.date('*t', os.time({ year = now.year, month = now.month, day = now.day + offset, hour = 12 }))
end

-- ISO 8601: the week belongs to the year of its Thursday
local function calendarWeek(thursday)
    return math.floor((thursday.yday - 1) / 7) + 1
end

local function set(meter, option, value)
    SKIN:Bang('!SetOption', meter, option, value)
end

local function showWeek(now)
    local weekday = (now.wday + 5) % 7 + 1     -- 1 = Monday
    for i = 1, 7 do
        local color
        if i == weekday then color = DARK elseif i < weekday then color = '#textColorDark#' else color = '#textColor#' end
        set('DayName' .. i, 'Text', NAMES[i])
        set('DayName' .. i, 'FontColor', i == weekday and DARK or '#textColorDark#')
        set('DayNumber' .. i, 'Text', day(now, i - weekday).day)
        set('DayNumber' .. i, 'FontColor', color)
    end
    set('CalendarWeek', 'Text', 'Week ' .. calendarWeek(day(now, 4 - weekday)))
    set('Today', 'X', SKIN:GetMeter('DayName' .. weekday):GetOption('X') - 20)
end

function Update()
    local now = os.date('*t')
    if shown ~= now.yday then
        shown = now.yday
        showWeek(now)
    end
    return (now.hour * 60 + now.min) / 1440 * 100
end

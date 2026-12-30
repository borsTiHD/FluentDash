-- DATEdash\Week.lua
return function(T)
    local function week(year, month, day, hour)
        local skin = T.skin({ now = os.time({ year = year, month = month, day = day, hour = hour or 12 }),
            meters = function() return { options = { X = 100 } } end })
        local script = T.load('DATEdash\\Week.lua', skin)
        return skin, script.Update()
    end

    local function check(title, date, number, monday, sunday)
        T.test('Calendar: ' .. title, function()
            local skin = week(date[1], date[2], date[3], date[4])
            T.equal(skin.option('CalendarWeek', 'Text'), 'Week ' .. number, 'Calendar week')
            T.equal(skin.option('DayNumber1', 'Text'), tostring(monday), 'Monday')
            T.equal(skin.option('DayNumber7', 'Text'), tostring(sunday), 'Sunday')
        end)
    end

    check('week 53 in the old year', { 2026, 12, 31 }, 53, 28, 3)
    check('week 53 goes on in the new year', { 2027, 1, 1 }, 53, 28, 3)
    check('first Monday after week 53', { 2027, 1, 4 }, 1, 4, 10)
    check('week 1 starts in the old year', { 2025, 12, 29 }, 1, 29, 4)
    check('leap year', { 2028, 2, 29 }, 9, 28, 5)
    check('daylight saving time starts', { 2026, 3, 29, 23 }, 13, 23, 29)
    check('daylight saving time ends', { 2026, 10, 25, 0 }, 43, 19, 25)

    T.test('Calendar: the current day is highlighted', function()
        local skin, value = week(2026, 12, 30, 6)
        T.equal(skin.option('DayNumber3', 'FontColor'), '20,20,20', 'Wednesday')
        T.equal(skin.option('DayNumber2', 'FontColor'), '#textColorDark#', 'Tuesday')
        T.equal(skin.option('DayNumber4', 'FontColor'), '#textColor#', 'Thursday')
        T.equal(value, 25, 'Part of the day')
    end)
end

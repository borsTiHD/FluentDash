-- Shared by SSDdash (Drives.lua) and its details window (SSDdetails.lua): places, limits and look of a drive.
--
-- S = dofile(SKIN:GetVariable('ROOTCONFIGPATH') .. 'SSDdash\\Shared.lua')(SKIN, H)   H = Helpers.lua or Details.lua

return function(SKIN, H)
    local S = {
        places = 12,                       -- drives in DriveMeasures.inc, Drives.inc and SSDdetails.ini
        lifeYellow = 20, lifeRed = 10,     -- remaining life of an SSD in percent
    }

    local KINDS = { 'Used', 'Free', 'Idle', 'Read', 'Write', 'Active', 'Graph' }   -- measures in DriveMeasures.inc

    -- Sets the measures of a place to a drive, no letter = turns them off. more = other measures of the skin that need the letter.
    function S.connect(place, letter, more)
        local function set(kind)
            local measure = 'measureDrive' .. place .. kind
            if letter then
                SKIN:Bang('!SetOption', measure, (kind == 'Used' or kind == 'Free') and 'Drive' or 'Name', letter .. ':')
                SKIN:Bang('!EnableMeasure', measure)
                SKIN:Bang('!UpdateMeasure', measure)
            else
                SKIN:Bang('!DisableMeasure', measure)
            end
        end
        for _, kind in ipairs(KINDS) do set(kind) end
        for _, kind in ipairs(more or {}) do set(kind) end
    end

    -- Yellow and red limit of the temperature, sensor = values of ReadSensors() in Drives.lua. The limit of the drive itself wins.
    function S.limits(sensor)
        if sensor.tempMax then return sensor.tempMax - 10, sensor.tempMax end
        local kind = sensor.hdd and 'HDD' or 'SSD'
        return H.var(kind .. 'TempYellowStarts'), H.var(kind .. 'TempRedStarts')
    end

    -- The area of a drive, light = brightness from 0 to 1
    function S.area(width, height, color, light)
        return string.format('Rectangle 0.5,0.5,%s,%d,6 | Fill Color %s,%.0f | StrokeWidth 1 | Stroke Color %s,%.0f',
            width, height, color, light > 0 and 70 * light or 1, color, 220 * light)
    end

    -- The circle of an idle drive is a little darker
    function S.dimmed(color) return color .. (color:find(',') and ',150' or '96') end

    return S
end

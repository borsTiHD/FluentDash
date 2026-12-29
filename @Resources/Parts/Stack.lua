-- Shows or hides parts of a skin that are below each other and moves the rest up. Options of the measure:
--   Header   = lower edge of what is always visible
--   Height   = height of the skin with all parts
--   Parts    = name, upper and lower edge of every part from top to bottom: GPUShowTemps 164 179 | GPUShowTop 256 326
--   OnToggle = actions after a part was shown or hidden (optional)
-- The name of a part is its variable in Variables.inc and the group of its meters. Their Y has to be a plain number.
-- The meter [Background] (Shape or Image) sets the height of the skin.

local GAP = 7                  -- smallest distance between two parts that are not next to each other with all parts
local P
local parts, sections = {}, {}
local header, height
local full = false

-- All options of the skin file, meters of a part are found by their group
local function readSkin()
    local section
    for line in (SKIN:ReadTextFile(SKIN:GetVariable('CURRENTFILE')) or ''):gmatch('[^\r\n]+') do
        local name = line:match('^%[(.+)%]%s*$')
        local key, value = line:match('^([%w@]+)%s*=%s*(.-)%s*$')
        if name then
            section = {}
            sections[name] = section
        elseif key and section then section[key] = value end
    end
end

-- Option of a meter or of its styles, the last style wins
local function option(name, key)
    local result = sections[name][key]
    if result then return result end
    for style in (sections[name].MeterStyle or ''):gmatch('[^|%s]+') do
        result = sections[style] and sections[style][key] or result
    end
    return result
end

local function readParts()
    local above = header
    for name, top, bottom in SELF:GetOption('Parts'):gmatch('(%w+)%s+(%d+)%s+(%d+)') do
        local part = { name = name, top = tonumber(top), bottom = tonumber(bottom), meters = {} }
        part.gap = part.top - above
        above = part.bottom
        for meter, options in pairs(sections) do
            if options.Meter and ('|' .. (option(meter, 'Group') or ''):gsub('%s', '') .. '|'):find('|' .. name .. '|', 1, true) then
                part.meters[meter] = tonumber(option(meter, 'Y'))
            end
        end
        parts[#parts + 1] = part
    end
end

function Layout()
    local bottom, neighbor = header, true
    for _, part in ipairs(parts) do
        local visible = P.shown(part.name)
        local top = bottom + (neighbor and part.gap or math.max(part.gap, GAP))
        for meter, y in pairs(part.meters) do
            -- Hidden meters go to the top, otherwise they would keep the skin large
            SKIN:Bang('!SetOption', meter, 'Y', visible and y - part.top + top or 0)
        end
        if visible then bottom = top + part.bottom - part.top else SKIN:Bang('!HideMeterGroup', part.name) end
        neighbor = visible
    end
    local result = full and height or bottom + height - parts[#parts].bottom
    if sections.Background.Shape then
        SKIN:Bang('!SetOption', 'Background', 'Shape', (sections.Background.Shape:gsub('^(Rectangle 0,0,%d+,)%d+', '%1' .. result)))
    else
        SKIN:Bang('!SetOption', 'Background', 'H', result)
    end
end

-- true: the skin needs its full height for something else
function Full(on)
    full = on
    Layout()
end

-- Context menu. Without a refresh, so graphs are kept.
function Toggle(name)
    P.toggle(name)
    Layout()
    if P.shown(name) then SKIN:Bang('!ShowMeterGroup', name) end
    local action = SELF:GetOption('OnToggle')
    if action ~= '' then SKIN:Bang(action) end
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

function Initialize()
    P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)
    header, height = tonumber(SELF:GetOption('Header')), tonumber(SELF:GetOption('Height'))
    readSkin()
    readParts()
end

-- Once after the skin was loaded (UpdateDivider=-1)
function Update()
    Layout()
end

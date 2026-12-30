-- Keeps a fixed distance (SnapGap) between the skins:
--   A skin that was moved with the mouse goes to the right distance from the skins and screen edges near it.
--   If the height of a skin changes, the skins right below follow.
-- The settings window turns this on or off for all skins (Snap in UserSettings.inc) and changes the distance.
--
-- Rainmeter has no action for the end of a move. It saves the position in Rainmeter.ini when the mouse button is released,
-- so a skin has been dropped when its saved position changes.

local REACH = 40               -- a skin snaps if it is not further away than this from its new place (pixels)
local TOLERANCE = 2            -- skins that are a little too far away still count as neighbors
local FAST = 250               -- time between two checks in milliseconds while the mouse is over the skin or the skin moves
local LIMIT = 1200             -- checks without a move until the fast checks stop
local PATIENCE = 120           -- checks until a position that was not changed with the mouse is accepted
local START = 3                -- updates until the height of the skin is valid

local P
local me, gap                  -- gap = SnapGap, can change at any time
local rects = {}               -- config -> position and size of the other skins, filled by ask()
local settled                  -- last position and size that was dealt with
local saved                    -- position in Rainmeter.ini at that time
local last, still = nil, 0     -- position of the last check, number of checks with the same position
local hover, running, idle = false, false, 0
local updates = 0

---------------------------------------------------------------- Positions

local function rect()
    local function size(name) return tonumber(SKIN:ReplaceVariables('[$SkinZoomed' .. name .. ']')) or 0 end
    return { x = SKIN:GetX(), y = SKIN:GetY(), w = size('W'), h = size('H') }
end

local function same(a, b) return a.x == b.x and a.y == b.y end

-- Settings of this skin in Rainmeter.ini (UTF-16), nil if the file cannot be read
local function settings()
    local file = io.open(SKIN:GetVariable('SETTINGSPATH') .. 'Rainmeter.ini', 'rb')
    if not file then return nil end
    local text = file:read('*a'):gsub('%z', '')
    file:close()
    local _, start = text:find('[' .. me .. ']', 1, true)
    if not start then return nil end
    return text:sub(start + 1, text:find('\n%[', start) or #text)
end

local function savedPosition()
    local section = settings()
    return section and (section:match('\nWindowX=([^\r\n]*)') or '') .. ' ' .. (section:match('\nWindowY=([^\r\n]*)') or '')
end

local function settle()
    settled, saved = rect(), savedPosition()
    last, still = settled, 0
end

-- Rainmeter only saves the position itself after a move with the mouse
local function move(x, y)
    -- "Snap to edges" of Rainmeter would also change this move, even next to hidden windows
    local section = settings()
    local edges = section and section:match('\nSnapEdges=(%d)') ~= '0'
    if edges then SKIN:Bang('!SnapEdges', '0') end
    SKIN:MoveWindow(x, y)
    if edges then SKIN:Bang('!SnapEdges', '1') end
    -- Positions with a unit (WindowX=50%) are left to Rainmeter
    if (savedPosition() or ''):match('^%-?%d+ %-?%d+$') then
        local now, file = rect(), SKIN:GetVariable('SETTINGSPATH') .. 'Rainmeter.ini'
        SKIN:Bang('!WriteKeyValue', me, 'WindowX', now.x, file)
        SKIN:Bang('!WriteKeyValue', me, 'WindowY', now.y, file)
    end
end

-- Asks all skins for their position, the answers arrive before this function continues
local function ask()
    rects = {}
    SKIN:Bang('!SetVariableGroup', 'SnapAsker', me, 'FluentDash')
    SKIN:Bang('!UpdateMeasureGroup', 'FluentSnap', '*')
    SKIN:Bang('!SetVariableGroup', 'SnapAsker', '', 'FluentDash')
    return rects
end

function Answer(config, x, y, w, h)
    if config ~= me then rects[config] = { config = config, x = x, y = y, w = w, h = h } end
end

-- Usable area of the screen with the center of the skin
local function screen(r)
    local x, y = r.x + r.w / 2, r.y + r.h / 2
    for i = 1, 16 do
        local function get(name) return tonumber(SKIN:GetVariable('WORKAREA' .. name .. '@' .. i)) end
        local left, top, width, height = get('X'), get('Y'), get('WIDTH'), get('HEIGHT')
        if not (left and top and width and height) then break end
        if x >= left and x < left + width and y >= top and y < top + height then
            return { left = left, top = top, right = left + width, bottom = top + height }
        end
    end
end

---------------------------------------------------------------- Snapping

-- Closest place in one direction. from, size = position and size in this direction, across, length = in the other one
local function closest(r, from, size, across, length, low, high)
    local best, distance = r[from], REACH + 1
    local function try(place)
        local d = math.abs(place - r[from])
        if d < distance then best, distance = place, d end
    end
    if low then
        try(low + gap)
        try(high - gap - r[size])
    end
    for _, n in pairs(rects) do
        -- Common part of both skins in the other direction, negative = distance
        local common = math.min(r[across] + r[length], n[across] + n[length]) - math.max(r[across], n[across])
        if common > -gap - REACH then
            try(n[from] + n[size] + gap)
            try(n[from] - gap - r[size])
            if common <= REACH then
                try(n[from])
                try(n[from] + n[size] - r[size])
            end
        end
    end
    return best
end

local function snap()
    ask()
    local r = rect()
    local area = screen(r) or {}
    r.x = closest(r, 'x', 'w', 'y', 'h', area.left, area.right)
    r.y = closest(r, 'y', 'h', 'x', 'w', area.top, area.bottom)
    if not same(r, rect()) then move(r.x, r.y) end
end

-- The skins below keep their distance after the height of this skin has changed
local function follow(before)
    ask()
    local own = rect()
    rects[me] = own

    local function below(r, oldBottom)
        for config, n in pairs(rects) do
            local function above(p) return p ~= n and p.y < n.y and p.x < n.x + n.w and n.x < p.x + p.w end
            if above(r) and (n.y - oldBottom <= gap + TOLERANCE or n.y < r.y + r.h + gap) then
                -- A wide skin stays below all skins above it
                local target = r.y + r.h + gap
                for _, p in pairs(rects) do
                    if above(p) then target = math.max(target, p.y + p.h + gap) end
                end
                local area = screen(n)
                if area then target = math.min(target, math.max(area.bottom - gap - n.h, n.y)) end
                if target ~= n.y then
                    local bottom = n.y + n.h
                    n.y = target
                    SKIN:Bang('!CommandMeasure', 'measureSnap', string.format('MoveTo(%d,%d)', n.x, n.y), config)
                    below(n, bottom)
                end
            end
        end
    end
    below(own, before.y + before.h)
    rects[me] = nil
end

-- Called by the skin above
function MoveTo(x, y)
    move(x, y)
    settle()
end

---------------------------------------------------------------- Checks

local function enabled()
    P.read()
    gap = tonumber(SKIN:GetVariable('SnapGap')) or 16
    return P.shown('Snap')
end

local function check()
    local now = rect()
    if not same(now, settled) then
        idle = 0
        still = same(now, last) and still + 1 or 0
        last = now
        if still > 0 then
            local position = savedPosition()
            if position ~= saved or (not position and still > 4) then
                if enabled() then snap() end
                settle()
            elseif still > PATIENCE then settle() end
        end
        return
    end
    last, still = now, 0
    if now.h ~= settled.h then
        local before = settled
        settled = now
        if updates > START and enabled() then follow(before) end
    end
    settled = now
end

-- Fast checks, only while the mouse is over the skin or the skin moves
local function run()
    running = true
    SKIN:Bang('[!Delay ' .. FAST .. '][!CommandMeasure measureSnap "Tick()"]')
end

function Tick()
    check()
    idle = idle + 1
    if (hover and idle < LIMIT) or not same(rect(), settled) then run() else running = false end
end

function Hover(on)
    hover, idle = on, 0
    if on and not running and settled then run() end
end

-- After a part of the skin was shown or hidden
function Resized()
    if settled then check() end
end

---------------------------------------------------------------- Start

function Initialize()
    P = dofile(SKIN:GetVariable('@') .. 'Parts\\Parts.lua')(SKIN)
    me = SKIN:GetVariable('CURRENTCONFIG')
    -- Variables.inc includes this file. It is empty until the settings window is used, without it every skin logs an error.
    local file = io.open(SKIN:GetVariable('ROOTCONFIGPATH') .. 'UserSettings.inc', 'a')
    if file then file:close() end
end

function Update()
    local asker = SKIN:GetVariable('SnapAsker', '')
    if asker ~= '' then
        local r = rect()
        if asker ~= me then
            SKIN:Bang('!CommandMeasure', 'measureSnap', string.format('Answer([[%s]],%d,%d,%d,%d)', me, r.x, r.y, r.w, r.h), asker)
        end
        return
    end
    updates = updates + 1
    if not settled then return settle() end
    check()
    if not running and not same(rect(), settled) then run() end
end

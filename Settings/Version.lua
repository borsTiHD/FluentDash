-- Installed version and the latest release on GitHub, for the settings window.
-- build.ps1 writes the version into [Metadata] of the skins of the package. In the repository it is not a version like 1.2.3,
-- so a working copy has none.
--
-- V = dofile(SKIN:GetVariable('CURRENTPATH') .. 'Version.lua')

local V = {}

-- 1.2.3 or 1.3.0-beta.1, nil for everything else
local function version(text)
    return text and (text:match('^%d+%.%d+%.%d+$') or text:match('^%d+%.%d+%.%d+%-[%w%.%-]+$'))
end

-- text = content of an .ini file of FrostDash
function V.installed(text)
    return version(text:match('\nVersion=[ \t]*([^\r\n]-)[ \t]*[\r\n]'))
end

-- json = answer of GitHub for the latest release, which is never a pre-release. nil if it is something else, e.g. an error
function V.latest(json)
    return version(json:match('"tag_name":%s*"v([^"]+)"'))
end

-- Is the latest release newer than the installed version? A release is newer than its own pre-releases.
function V.newer(latest, installed)
    local a, b = { latest:match('(%d+)%.(%d+)%.(%d+)') }, { installed:match('(%d+)%.(%d+)%.(%d+)') }
    for i = 1, 3 do
        local difference = tonumber(a[i]) - tonumber(b[i])
        if difference ~= 0 then return difference > 0 end
    end
    return installed:find('-', 1, true) ~= nil and not latest:find('-', 1, true)
end

return V

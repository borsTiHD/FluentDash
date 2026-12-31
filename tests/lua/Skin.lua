-- A skin for the tests. It has no measures and meters of its own, it remembers the bangs of a script.
--
-- options: variables, measures = { name = { text, value, options } } or a function(name), meters (the same),
--          texts = { what ReplaceVariables gets = its result }, self = options of the script measure, now = time
-- skin.option(section, name) = last value set with !SetOption
-- skin.visible[name]         = last !ShowMeter, !HideMeter or the same of a group
-- skin.enabled[name]         = last !EnableMeasure or !DisableMeasure
-- skin.bangs                 = all bangs as text, skin.log = everything that was printed

return function(T)
    return function(options)
        local skin = { bangs = {}, visible = {}, enabled = {}, log = {}, set = {}, now = options.now or os.time() }
        local variables = {
            ['@'] = T.root .. '@Resources\\', ROOTCONFIGPATH = T.work, CURRENTPATH = '', CURRENTCONFIG = 'FrostDash\\Test', ROOTCONFIG = 'FrostDash',
            textColor = 'text', textColorDark = 'dark', RedColor = 'red', YellowColor = 'yellow', GreenColor = 'green',
        }
        for name, value in pairs(options.variables or {}) do variables[name] = tostring(value) end

        function skin.option(section, name) return skin.set[section .. '|' .. name] end

        local function section(list, name)
            local entry = type(list) == 'function' and list(name) or type(list) == 'table' and list[name]
            if not entry then return nil end
            return {
                GetStringValue = function() return entry.text or '' end,
                GetValue = function() return entry.value or 0 end,
                GetOption = function(_, key, default) return skin.option(name, key) or entry.options and entry.options[key] or default or '' end,
                GetName = function() return name end,
            }
        end

        skin.self = section({ self = { options = options.self } }, 'self')
        function skin:GetMeasure(name) return section(options.measures, name) end
        function skin:GetMeter(name) return section(options.meters, name) end
        function skin:GetVariable(name, default) return variables[name] or default end
        function skin:ReplaceVariables(text) return options.texts and options.texts[text] or text end

        local SHOW = { ['!ShowMeter'] = true, ['!ShowMeterGroup'] = true, ['!HideMeter'] = false, ['!HideMeterGroup'] = false }
        local ENABLE = { ['!EnableMeasure'] = true, ['!DisableMeasure'] = false }
        function skin:Bang(...)
            local bang = {}
            for i = 1, select('#', ...) do bang[i] = tostring((select(i, ...))) end
            skin.bangs[#skin.bangs + 1] = table.concat(bang, ' ')
            local name = bang[1]
            if name == '!SetOption' then skin.set[bang[2] .. '|' .. bang[3]] = bang[4]
            elseif name == '!SetVariable' then variables[bang[2]] = bang[3]
            elseif SHOW[name] ~= nil then skin.visible[bang[2]] = SHOW[name]
            elseif ENABLE[name] ~= nil then skin.enabled[bang[2]] = ENABLE[name] end
        end

        return skin
    end
end

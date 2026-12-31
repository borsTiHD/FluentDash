-- @Resources\Colors.lua
return function(T)
    T.test('Colors: normal, yellow and red', function()
        local measure = { value = 0 }
        local skin = T.skin({
            measures = { measureLoad = measure }, variables = { Yellow = 70, Red = 90 },
            self = { Colors = 'Bar BarColor measureLoad Yellow Red GreenColor | Text% FontColor measureLoad Yellow Red textColor' },
        })
        local script = T.load('@Resources\\Colors.lua', skin)
        script.Initialize()
        local result = {}
        for _, value in ipairs({ 0, 69.9, 70, 89.9, 90, 100, 10 }) do
            measure.value = value
            script.Update()
            result[#result + 1] = skin.option('Bar', 'BarColor') .. '/' .. skin.option('Text%', 'FontColor')
        end
        T.equal(table.concat(result, ' '), 'green/text green/text yellow/yellow yellow/yellow red/red red/red green/text', 'Colors')
        T.equal(#skin.bangs, 8, 'Only changes are sent')
    end)
end

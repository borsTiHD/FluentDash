-- Graphs of a skin, the details windows have them in Details.lua. It has to be the last measure of the skin, so that it sees the
-- current values. Its option Graphs lists the meters: RamGraph | Core<1-32>Graph

-- G is global, the settings window calls G.style()

function Initialize()
    G = dofile(SKIN:GetVariable('@') .. 'Graph\\Graph.lua')(SKIN, SELF:GetOption('Graphs'))
end

function Update()
    G.sample()
    G.draw()
end

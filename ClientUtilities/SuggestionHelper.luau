local OciUtility = require(script.Parent.OciUtility)

local m = {
    Min = 0;
    Max = 0;
    Position = 0;
    Content = {};
}
m.Update = function(Min: number?, Max: number?)
    if m.Content == nil or m.Position == nil then return end;
    if Min == nil then Min = 1; end;
    if Max == nil then Max = #m.Content end;
    m.Min = Min;
    m.Max = Max;
    m.Position = math.clamp(m.Position,m.Min,math.max(m.Max,m.Min))
    m.Content = m.Content;
    return m.Content[m.Position]
end

function m.Result(Text: string,AddTo: {int: string}, List: {int: string})
    if Text == nil or AddTo == nil or List == nil then return end;
    Text = Text:lower()
    local TextLength = #Text;
    for _,v: string in ipairs(List) do
        local filtered = OciUtility.extractValue(v)
        if filtered == nil then continue end;
        local loweredv = filtered:lower()
        local vlength = #loweredv;
        if TextLength <= vlength --[[and Text ~= loweredv]] then
            if loweredv:sub(1,TextLength) == Text then
                OciUtility.tins(AddTo,v)
            end
        end
    end
end
return m;
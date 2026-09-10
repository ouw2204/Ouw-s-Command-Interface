local OciUtility = require(script.Parent.OciUtility)

local m = {
    Min = 0;
    Max = 0;
    Position = 0;
    Content = {};
}
--< Position lookup for m.Content.
--< Content only ever changes length when it changes at all(append, remove, clear), so a
--< cached count is enough to know when the map went stale. Keeps the per entry lookups
--< off table.find, which is what makes long lists crawl.
local Index = {};
local IndexedCount = nil;
m.Reindex = function()
    OciUtility.tc(Index)
    for i,v in ipairs(m.Content) do
        if Index[v] == nil then
            Index[v] = i;
        end
    end
    IndexedCount = #m.Content;
end
--< Returns the position of Value in m.Content, or nil when it isn't in there.
m.IndexOf = function(Value: any)
    if Value == nil or m.Content == nil then return end;
    if IndexedCount ~= #m.Content then
        m.Reindex()
    end
    return Index[Value]
end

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

--< Fills AddTo with every entry of List that contains Text (case-insensitive).
--< Entries that start with Text are added before entries that merely contain it.
--< Returns a table of match info per entry: {Prefix: boolean, Length: number}
function m.Result(Text: string,AddTo: {int: string}, List: {int: string})
    if Text == nil or AddTo == nil or List == nil then return end;
    Text = Text:lower()
    local TextLength = #Text;
    local Info = {};
    local Partial = {};
    for _,v: string in ipairs(List) do
        local filtered = OciUtility.extractValue(v)
        if filtered == nil then continue end;
        local loweredv = filtered:lower()
        local vlength = #loweredv;
        if TextLength > vlength then continue end;
        local start = loweredv:find(Text,1,true)
        if start == nil then continue end;
        Info[v] = {Prefix = start == 1, Length = vlength};
        if start == 1 then
            OciUtility.tins(AddTo,v)
        else
            OciUtility.tins(Partial,v)
        end
    end
    for _,v in ipairs(Partial) do
        OciUtility.tins(AddTo,v)
    end
    return Info
end

--< Sorts List by: priority (high -> low), prefix matches first, shorter names first.
function m.Sort(List: {int: string}, Info: {[any]: {Prefix: boolean, Length: number}}?, Priorities: {[string]: number}?)
    if List == nil then return end;
    Info = Info or {};
    Priorities = Priorities or {};
    local function priorityOf(v)
        local name = OciUtility.extractValue(v)
        return Priorities[name] or Priorities[v] or 0
    end
    OciUtility.tsort(List,function(a,b)
        local pa, pb = priorityOf(a), priorityOf(b)
        if pa ~= pb then return pa > pb end;
        local ia, ib = Info[a], Info[b]
        local prefa = ia ~= nil and ia.Prefix or false
        local prefb = ib ~= nil and ib.Prefix or false
        if prefa ~= prefb then return prefa end;
        local la = (ia and ia.Length) or #OciUtility.extractValue(a)
        local lb = (ib and ib.Length) or #OciUtility.extractValue(b)
        return la < lb
    end)
end
return m;

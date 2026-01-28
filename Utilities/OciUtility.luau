
local m; m= {
    ts =tostring;
    tr = table.remove;
    tf = table.find;
    tins = table.insert;
    tsort = table.sort;
    tc = table.clear;
    tof = typeof,
    tabletxt = "table",
    sortFunction = function(a: string,b: string)
        return #m.extractValue(a) < #m.extractValue(b)
    end,
    splitString = function(str)
        local result = {}
        local current = ""
        local inQuotes = false
        local quoteChar = nil  -- Tracks which quote type is currently active (' or ")

        for i = 1, #str do
            local char = str:sub(i, i)

            if (char == '"' or char == "'") then
                if inQuotes and char == quoteChar then
                    -- Closing quote - add the accumulated string
                    table.insert(result, current)
                    current = ""
                    inQuotes = false
                    quoteChar = nil
                elseif not inQuotes then
                    -- Opening quote - save any previous non-quoted text first
                    if current ~= "" then
                        table.insert(result, current)
                        current = ""
                    end
                    inQuotes = true
                    quoteChar = char
                else
                    -- Inside quotes, but different quote char — treat as normal char
                    current = current .. char
                end
            elseif char == " " and not inQuotes then
                -- Space outside quotes - split here
                if current ~= "" then
                    table.insert(result, current)
                    current = ""
                end
            else
                -- Regular character or space inside quotes
                current = current .. char
            end
        end

        -- Add the last segment if it exists
        if current ~= "" then
            table.insert(result, current)
        end

        return result
    end,
    extractValue = function(v: {Name: string?, Text: string? , Image: string?} | string)
    if v == nil then return end;
    if m.tof(v) == m.tabletxt then
        return v.Name or v.Text or v.Image or ""
    else
        return v
    end
end
};
return m
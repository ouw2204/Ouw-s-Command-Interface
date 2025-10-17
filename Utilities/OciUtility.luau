local pattern = '"[^"]*"|[^%s]+'
local m = {
    ts =tostring;
    tr = table.remove;
    tf = table.find;
    tins = table.insert;
    tsort = table.sort;
    tc = table.clear;
    sortFunction = function(a: string,b: string)
        return #a < #b
    end,
    splitString = function(str)
        local result = {}
        local current = ""
        local inQuotes = false
        
        for i = 1, #str do
            local char = str:sub(i, i)
            
            if char == '"' then
                if inQuotes then
                    -- Closing quote - add the accumulated string (without outer quotes)
                    table.insert(result, current)
                    current = ""
                    inQuotes = false
                else
                    -- Opening quote - save any previous non-quoted text first
                    if current ~= "" then
                        table.insert(result, current)
                        current = ""
                    end
                    inQuotes = true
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
    end
};
return m
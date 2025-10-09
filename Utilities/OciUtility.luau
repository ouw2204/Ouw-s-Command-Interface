local m = {
    ts =tostring;
    tr = table.remove;
    tf = table.find;
    tins = table.insert;
    tsort = table.sort;
    sortFunction = function(a: string,b: string)
        return #a > #b
    end
};
return m
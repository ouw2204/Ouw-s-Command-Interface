local tins = table.insert
local OciTypes = require(script.Parent.Parent.OCITypes)
return {
    Player = function(CommandString: {string}?, Commands: {[number]: OciTypes.CompressedCommand?})
        local Tb = {
            "Me";
        }
        for _,v in ipairs(game.Players:GetPlayers()) do
            table.insert(Tb,v.Name);
        end
        return Tb
    end;
    Players = function(CommandString: {string}?, Commands: {[number]: OciTypes.CompressedCommand?})
        local Tb = {
            "Me";
            "All";
            "All Except Me";
        }
        for _,v in ipairs(game.Players:GetPlayers()) do
            table.insert(Tb,v.Name);
        end
        return Tb
    end;
    Commands = function(CommandString: {string}?, Commands: {[number]: OciTypes.CompressedCommand?})
        local CommandsExtracted = {};
        local Priorities = {};
        for _,v in Commands do
            tins(CommandsExtracted,v.Name)
            Priorities[v.Name] = (v.Content and v.Content.Priority) or 0;
        end
        return CommandsExtracted,true,Priorities;
    end; 
    Boolean = {
        "true",
        "false"
    }
}
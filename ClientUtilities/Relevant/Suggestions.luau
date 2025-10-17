local Helper = require(script.Parent.Parent.SuggestionHelper)
local OciUtility = require(script.Parent.Parent.OciUtility)
local OciTypes = require(script.Parent.Parent.OCITypes)
return {
    Player = function(CurrentText: string,Commands: {[number]: OciTypes.CompressedCommand?})
        local Tb = {
            "Me";
        }
        for _,v in ipairs(game.Players:GetPlayers()) do
            table.insert(Tb,v.Name);
        end
        local Res = {};
        Helper.Result(CurrentText,Tb,Res);
        return Res
    end;
    Players = function(CurrentText: string,Commands: {[number]: OciTypes.CompressedCommand?})
        local Tb = {
            "Me";
            "All";
            "All Except Me";
        }
        for _,v in ipairs(game.Players:GetPlayers()) do
            table.insert(Tb,v.Name);
        end
        local Res = {};
        Helper.Result(CurrentText,Tb,Res);
        return Res
    end;
    Commands = function(CurrentText: string,Commands: {[number]: OciTypes.CompressedCommand?}) 
        local AddTo = {};
        local CommandsExtracted = {};
        for _,v in Commands do
            OciUtility.tins(CommandsExtracted,v.Name)
        end
        Helper.Result(CurrentText,CommandsExtracted,AddTo);
        OciUtility.tsort(AddTo,OciUtility.sortFunction)
        return AddTo;
    end; 
}
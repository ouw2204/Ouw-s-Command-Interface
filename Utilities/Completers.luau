local Helper = require(script.Parent.AutoCompleteHelper)
local OciUtility = require(script.Parent.OciUtility)
return {
    Player = function(CurrentText: string,AddTo: {int: string},Commands: {[string]: any})
        
    end;
    Commands = function(CurrentText: string,AddTo: {int: string},Commands: {[string]: any})
        local CommandsExtracted = {};
        for _,v in Commands do
            OciUtility.tins(CommandsExtracted,v.Name)
        end
        Helper.Result(CurrentText,CommandsExtracted,AddTo);
    end;
}
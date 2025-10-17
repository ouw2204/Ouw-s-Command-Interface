local Types = require(script.Parent.Parent.OCITypes)

local AllText = "all";
local AllExceptMeText = "all except me";
local MeTxt = "me"


return {
    Player = function(CompleterGet: string, CommandString: Types.CommandStringType)
        local Completer = CompleterGet:lower()

        if Completer == MeTxt then
            return game.Players.LocalPlayer;
        else
            return game.Players:FindFirstChild(CompleterGet)
        end
    end,
    Players = function(CompleterGet: string, CommandString: Types.CommandStringType)
        local Completer = CompleterGet:lower()

        if Completer == MeTxt then
            return {game.Players.LocalPlayer};
        elseif Completer == AllText then
            return game.Players:GetPlayers()
        elseif Completer == AllExceptMeText then
            local finaltb = game.Players:GetPlayers()
            table.remove(finaltb,table.find(finaltb,game.Players))
            return finaltb;
        else
            return {game.Players:FindFirstChild(CompleterGet)}
        end  
    end
}
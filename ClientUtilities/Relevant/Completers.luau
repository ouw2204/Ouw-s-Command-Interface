local Types = require(script.Parent.Parent.OCITypes)

local AllText = "all";
local AllExceptMeText = "all except me";
local MeTxt = "me"


return {
    Player = function(CurrentText: string, CommandString: {string}?)
        local Completer = CurrentText:lower()

        if Completer == MeTxt then
            return game.Players.LocalPlayer;
        else
            return game.Players:FindFirstChild(CurrentText)
        end
    end,
    Players = function(CurrentText: string, CommandString: {string}?)
        local Completer = CurrentText:lower()

        if Completer == MeTxt then
            return {game.Players.LocalPlayer};
        elseif Completer == AllText then
            return game.Players:GetPlayers()
        elseif Completer == AllExceptMeText then
            local finaltb = game.Players:GetPlayers()
            table.remove(finaltb,table.find(finaltb,game.Players))
            return finaltb;
        else
            return {game.Players:FindFirstChild(CurrentText)}
        end  
    end,
    Boolean = function(CurrentText)
        local Completer = CurrentText:lower()
        return Completer == "true"
    end
}
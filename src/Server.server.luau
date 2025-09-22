local Players = game:GetService("Players")
local Configuration = require(script.Parent.Configuration)

Players.PlayerAdded:Connect(function(player: Player)
    local Id = player.UserId;
    local clearanceLevel = 0;
    if Configuration.Ids[Id] then
        clearanceLevel = Configuration.Ids[Id]
    end
end)
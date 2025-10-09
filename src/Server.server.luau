local Players = game:GetService("Players")
local Configuration = require(script.Parent.Utilities.Configuration)
local placeId = game.PlaceId
local Commands = {};
local Counter = 1;
for _,v in script.Parent.Commands:GetDescendants() do
    if v:IsA("ModuleScript") then
        Commands[Counter] = {Name = v.Name, Content = require(v)};
        Counter += 1;
    end
end
--< remote created here >--
local Remote = Instance.new("RemoteEvent");
Remote.Name = "Ouw-s-Command-Interface";
Remote.Parent = game.ReplicatedStorage;

--< player added >--
Players.PlayerAdded:Connect(function(Player: Player)
    local clearanceLevel = 0;
    if Configuration.Permissions ~= nil then
        if Configuration.Permissions.Ids ~= nil and Configuration.Permissions.Ids[Player.UserId] then
            clearanceLevel = Configuration.Permissions.Ids[Player.UserId]
        end
        if Configuration.Permissions.Group ~= nil then
            local Id = Configuration.Permissions.Group.Id
            local Rank = Player:GetRankInGroup(Id)
            if Rank ~= nil and Configuration.Permissions.Group.Ranks[Rank] > clearanceLevel then
                clearanceLevel = Configuration.Permissions.Group.Ranks[Rank]
            end
        end
        if Configuration.Permissions.Names ~= nil then
            local Clearance = Configuration.Permissions.Names[Player.Name]
            if Clearance ~= nil and Clearance > clearanceLevel then
                clearanceLevel = Clearance
            end
        end
        if Configuration.PlaceIds ~= nil and Configuration.PlaceIds[placeId] and Configuration.PlaceIds[placeId] > clearanceLevel then
            clearanceLevel = Configuration.PlaceIds[placeId]
        end
    end
    if clearanceLevel ~= nil and clearanceLevel > 0 then
        local PlayerGui = Player:WaitForChild("PlayerGui");

        local OCI = Instance.new("ScreenGui");
        OCI.ResetOnSpawn = false;
        OCI.DisplayOrder = 999999999;
        OCI.Name = "OCI Client";
        OCI.ScreenInsets = Enum.ScreenInsets.None;
        script.Parent.Client:Clone().Parent = OCI;
        OCI.Parent = PlayerGui;

        local ToSend = {};
        for i,v in ipairs(Commands) do
            if v.Content.Clearance >= clearanceLevel then
                ToSend[i] = v;
            end
        end
        Remote:FireClient(Player, clearanceLevel, ToSend);
    end
end)
local Players = game:GetService("Players")
local Configuration = require(script.Parent.Utilities.Configuration)
local Types = require(script.Parent.Utilities.OCITypes)
local Commands = {};
local Counter = 1;
local OCIServerHolder = Instance.new("Folder");
OCIServerHolder.Name = "OCIServerHolder";
OCIServerHolder.Parent = game.ReplicatedStorage;

local ClearanceCache = {};


function getClearance(Player: Player,Config: Configuration.PermissionType,SkipPlayerCheck: boolean?)
    if not SkipPlayerCheck then
        if ClearanceCache[Player.UserId] then
            return ClearanceCache[Player.UserId]
        end
    end
    if Config == nil or Player == nil then return 0 end;
    local clearanceLevel = Config.Default or 0;
    
    if Player ~= nil and Config ~= nil then
        if Config.Ids ~= nil and Config.Ids[Player.UserId] then
            clearanceLevel = Config.Ids[Player.UserId]
        end
         if Config.Group ~= nil then
            local Id = Config.Group.Id
            local Rank = Player:GetRankInGroup(Id)
            if Rank ~= nil and Config.Group.Ranks ~= nil and Config.Group.Ranks[Rank] ~= nil and Config.Group.Ranks[Rank] > clearanceLevel then
                clearanceLevel = Config.Group.Ranks[Rank]
            elseif Config.Group.UseGroupRanks then
                if Rank > clearanceLevel then
                    clearanceLevel = Rank
                end
            end
        end
        if Config.Names ~= nil then
            local Clearance = Config.Names[Player.Name]
            if Clearance ~= nil and Clearance > clearanceLevel then
                clearanceLevel = Clearance
            end
        end
        if Config.PlaceIds ~= nil then
            local placeValue = Config.PlaceIds[game.PlaceId]
            if placeValue ~= nil then
                if typeof(placeValue) == "table" then
                    placeValue = getClearance(Player,placeValue,true)
                end
            end
            if placeValue ~= nil and placeValue > clearanceLevel then
                clearanceLevel = placeValue;
            end
        end
    end
    if not SkipPlayerCheck then
        ClearanceCache[Player.UserId] = clearanceLevel;
    end
    return clearanceLevel
end

--< removing
game.Players.PlayerRemoving:Connect(function(player)
    if ClearanceCache[player.UserId] then
        ClearanceCache[player.UserId] = nil;
    end
end)

local CommandsFolder = script.Parent.Commands;
CommandsFolder.Name = "Commands";
CommandsFolder.Parent = OCIServerHolder;

script.Parent.Utilities.Parent = OCIServerHolder;

for _,v in CommandsFolder:GetDescendants() do
    if v:IsA("ModuleScript") and v.Name ~= "Server" and v.Name ~= "Client" then
        local req = require(v)
        if req ~= nil and typeof(req) == "table" and (req.Client ~= nil or req.Server ~= nil) then
            Commands[Counter] = {Name = v.Name, Content = req};
            Commands[Counter].Content.Client = nil;
            Counter += 1;
        else
            req = nil;
        end
    end
end

local OCIFolder = game.ReplicatedStorage:FindFirstChild("OCIFolder")
if OCIFolder ~= nil then

    local OCIConfiguration = OCIFolder:FindFirstChild("Configuration")
    if OCIConfiguration ~= nil then
        for i,v in pairs(require(OCIConfiguration)) do
            Configuration[i] = v;
        end
    end

    local OCICommands = OCIFolder:FindFirstChild("Commands")
    if OCICommands then
        for _,v in pairs(OCICommands:GetDescendants()) do
            local req = require(v)
            if req ~= nil and typeof(req) == "table" and (req.Client ~= nil or req.Server ~= nil) then
                Commands[Counter] = {Name = v.Name, Content = req};
                Commands[Counter].Content.Client = nil;
                Counter += 1;
            else
                req = nil;
            end
        end
     end
end

--< remote created here >--
local Remote = Instance.new("RemoteEvent");
Remote.Name = "Remote";
Remote.Parent = OCIServerHolder;
local RemoteFunction = Instance.new("RemoteFunction");
RemoteFunction.Name = "RemoteFunction";
RemoteFunction.Parent = OCIServerHolder;
local Bindable = Instance.new("BindableEvent");
Bindable.Name = "Client"
Bindable.Parent = OCIServerHolder
--< audit hook for the host game: (Player, Command, Allowed, ...) on every named command >--
local CommandRan = Instance.new("BindableEvent");
CommandRan.Name = "CommandRan"
CommandRan.Parent = OCIServerHolder
--< player added >--

RemoteFunction.OnServerInvoke = function(Player: Player,Command: string,...)
    for i,v in pairs(Commands) do
        if v.Name == Command then
            --< anyone can invoke the remote, so a refusal is reported too >--
            local Allowed = getClearance(Player,Configuration.Clearances) >= v.Content.Clearance
            CommandRan:Fire(Player, Command, Allowed, ...)
            if not Allowed then continue end
            local Msg;
            local ret, errormsg = pcall(function(...)
                Msg = v.Content.Server(Player, ...)

            end,...)
            if ret == false then
                local Content: Types.msgType = {
                    Content = `['{Command}' Errored from the [server]<Color=rgb(152, 194, 219), StrokeTransparency = 1, Transparency = 0>: ]<Transparency=.35> {errormsg}`;
                    BgColor = Color3.new(1,0,0);
                    FgColor = Color3.new(1,1,1)
                }
                return Content;
            end
            if Msg ~= nil then
                return Msg,true;
                
            end
        end
    end
end
local checkplayer = function(Player: Player)
    local clearanceLevel = getClearance(Player,Configuration.Clearances)
    if clearanceLevel ~= nil and clearanceLevel > 0 then
        local PlayerGui = Player:WaitForChild("PlayerGui");

        local OCI = Instance.new("ScreenGui");
        OCI.ResetOnSpawn = false;
        OCI.DisplayOrder = 999999999;
        OCI.Name = "OCI Client";
        OCI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
        --OCI.ScreenInsets = Enum.ScreenInsets.None;
        script.Parent.Client:Clone().Parent = OCI;
        
        OCI.Parent = PlayerGui;

        local ToSend = {};
        for _,v in ipairs(Commands) do
            if clearanceLevel >= v.Content.Clearance then
                table.insert(ToSend,v.Name)
            end
        end
        Remote:FireClient(Player, clearanceLevel, ToSend, CommandsFolder);
    end
end
for _,v in ipairs(Players:GetPlayers()) do
    checkplayer(v)
end
Players.PlayerAdded:Connect(checkplayer)
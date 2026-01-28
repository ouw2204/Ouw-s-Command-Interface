local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Faye = require(ReplicatedStorage.Packages.faye)
local Players = game:GetService("Players")
local Player = Players.LocalPlayer;
local HolderFolder = game.ReplicatedStorage:WaitForChild("OCIServerHolder")
local Remote: RemoteEvent = HolderFolder.Remote
local _, Strings: {string}, CommandsFolder: Folder = Remote.OnClientEvent:wait()
local UserInputService: UserInputService = game:GetService("UserInputService")
local Main = require(script.Components.Main)
local Configuration = require(script.ClientUtilities.Configuration)
local OCITypes = require(script.ClientUtilities.OCITypes)
local OciUtility = require(script.ClientUtilities.OciUtility)
local Data: {number: OCITypes.CompressedCommand} = {};

local OCIFolder = game.ReplicatedStorage:FindFirstChild("OCIFolder")

do

    local OCIConfiguration = (OCIFolder ~= nil and OCIFolder:FindFirstChild("Configuration")) or nil
    if OCIConfiguration ~= nil then
        for i,v in pairs(require(OCIConfiguration)) do
            Configuration[i] = v;
        end
    end

    local OCICommandsCommandsFolder = (OCIFolder ~= nil and OCIFolder:FindFirstChild("Commands")) or nil
    for i,v in pairs(Strings) do
        Data[i] = {Name = v, Content = require( (OCICommandsCommandsFolder ~= nil and OCICommandsCommandsFolder:FindFirstChild(v,true)) or CommandsFolder:FindFirstChild(v) )}
        if Data[i].Content.Server then
            Data[i].Content.Server = true;
        end
    end
end;
local Numb = 0;
local ResetTime = .25;


local NotificationFrame = Instance.new("ScrollingFrame");
NotificationFrame.Name = "Content";
NotificationFrame.Parent = script.Parent;
NotificationFrame.BorderSizePixel = 0;
NotificationFrame.ZIndex = -1;
NotificationFrame.Size = UDim2.fromScale(1,1);
NotificationFrame.ScrollBarThickness = 0;
NotificationFrame.BackgroundTransparency = 1;
local List = Instance.new("UIListLayout")
List.SortOrder = Enum.SortOrder.LayoutOrder;
List.HorizontalAlignment = Enum.HorizontalAlignment.Center;
List.VerticalAlignment = Enum.VerticalAlignment.Top;
List.Parent = NotificationFrame;
List.Padding = UDim.new(0,5);
local update = function()
    local X,Y = List.AbsoluteContentSize.X,List.AbsoluteContentSize.Y
    local Abs = NotificationFrame.AbsoluteSize;
    NotificationFrame.CanvasSize = UDim2.fromOffset(X,Y)
    if  X > Abs.X or  Y > Abs.Y then
        NotificationFrame.ScrollingEnabled = true;
    else
        NotificationFrame.ScrollingEnabled = false;
    end
end
List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
update()

local Opened
function Close()
    if Opened ~= nil then
        Opened();
        Opened = nil;
    end
end

local CurentThread = nil;
local ClearChatCommandLog = require(script.Components.Feedback.ClearChatCommandLog)
local PerformCommand = require(script.PerformCommand)
if Configuration.Prefix then 
    Player.Chatted:Connect(function(Chat)
        if string.sub(Chat,1,1) == Configuration.Prefix then
            local CommandLine = string.sub(Chat,2,#Chat)
            local Keys = OciUtility.splitString(CommandLine)
            if #Keys >0 then
                local Command = Keys[1];
                table.remove(Keys,1)
                for _,v in ipairs(Data) do
                    if v.Name:lower() == Command:lower() then
                        if CurentThread == nil or not CurentThread.IsActive then
                            CurentThread = Faye.new();
                            ClearChatCommandLog(NotificationFrame,CurentThread)
                        end
                        PerformCommand(CurentThread,NotificationFrame,v,Keys)
                        break;
                    end
                end
            end
            
        end
    end)
end;
if Configuration.Toggle ~= nil and Configuration.Toggle.Keycode ~= nil and Configuration.Toggle.KeycodeReps ~= nil then
    local TextInput = Instance.new("Frame");
    TextInput.ZIndex = 1;
    TextInput.Size = UDim2.fromScale(1,1);
    TextInput.BackgroundTransparency = 1;
    TextInput.Parent = script.Parent;
    TextInput.Name = "TextInputCapture";
    UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
        if input.KeyCode == Configuration.Toggle.Keycode then
            Numb += 1;
            if Numb >= (Configuration.Toggle.KeycodeReps or 2) then
                if Opened == nil and gameProcessedEvent == false then
                    task.wait()
                    task.wait()
                    Opened = Main(TextInput, Data, Configuration.Toggle.Keycode,Configuration.Toggle.KeycodeReps);
                else
                    Close()
                end
            end
            task.wait(ResetTime)
            Numb -= 1;
        end
    end)
end

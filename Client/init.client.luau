local Remote: RemoteEvent = game.ReplicatedStorage:WaitForChild("Ouw-s-Command-Interface")
local CleranceLevel: number, Data: any = Remote.OnClientEvent:wait()

local UserInputService: UserInputService = game:GetService("UserInputService")
local Main = require(script.Components.Main)
local Configuration = require(script.Utilities.Configuration)

local Numb = 0;
local ResetTime = .25;

local Opened
function Close()
    if Opened ~= nil then
        Opened();
        Opened = nil;
    end
end
if Configuration.Toggle.Keycode ~= nil then
    UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
        if gameProcessedEvent == false and input.KeyCode == Configuration.Toggle.Keycode then
            Numb += 1;
            if Numb >= (Configuration.Toggle.KeycodeReps or 2) then
                if Opened == nil then
                    Opened = Main(script.Parent, game.Players.LocalPlayer, CleranceLevel, Data,Close);
                else
                    Close()
                end
            end
            task.wait(ResetTime)
            Numb -= 1;
        end
    end)
end

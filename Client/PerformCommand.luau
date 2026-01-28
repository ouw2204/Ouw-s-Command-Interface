local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Packages.faye);
local OCITypes = require(script.Parent.ClientUtilities.OCITypes)
local Completers = require(script.Parent.ClientUtilities.Relevant.Completers)
local Message = require(script.Parent.Components.Feedback.Message)
local PostCommand = require(script.Parent.Components.Feedback.Command)
local Remote: RemoteFunction = game.ReplicatedStorage:FindFirstChild("OCIServerHolder")
if Remote ~= nil then
    Remote = Remote.RemoteFunction
end

return function (Thread: Types.Thread, Target: Instance, Command: OCITypes.CompressedCommand, CommandString: {[number]: string})
    local Params;
    local Passed = true;
    local Reason = "";
    local CommandToString;
    if string.find(Command.Name," ") then
        CommandToString = ` "{string.gsub(Command.Name,'"',"")}"`
    else
        CommandToString = Command.Name
    end
    for i = 1,#Command.Content.Keys do
        local KeyContent = Command.Content.Keys[i];
        if CommandString[i] == nil and KeyContent.Required == true then Passed = false; Reason = `Missing param no. {i}, [{KeyContent.Name or KeyContent.Type}:{KeyContent.Type}]<transparency = .25>`; break end;
        local corresponding = CommandString[i];
        if corresponding then
            if string.find(corresponding, " " ) then
                CommandToString ..= ` "{string.gsub(corresponding,'"',"")}"`
            else
                CommandToString ..= ` {corresponding}`
            end
        end;
        if KeyContent.Completer ~= nil then
            corresponding = KeyContent.Completer(corresponding,CommandString)
        elseif Completers[KeyContent.Type] then
           corresponding = Completers[KeyContent.Type](corresponding,CommandString)
        end
       if KeyContent.Required and corresponding == nil then
        Passed = false; Reason = `Param no. {i} is invalid, must be [{KeyContent.Name or KeyContent.Type}:{KeyContent.Type}]<transparency = .25>`; break;
       else
        if Params == nil then
            Params = {};
        end
        Params[i] = corresponding
       end
    end
    local ContentFrame = Target.Parent:FindFirstChild("Content")
    if Passed then
        local Failed = false;
        if Command.Content.Client then
            local ret, ret2 = pcall(function()
                Command.Content.Client(Thread,ContentFrame,table.unpack(Params))
            end)
            if ret == false then
                Failed = true;
                Message(Thread,ContentFrame or Target, {
                    Content = `['{Command.Name}' Errored from the client: ]<Transparency=.35> {ret2}`;
                    BgColor = Color3.new(1,0,0);
                    FgColor = Color3.new(1,1,1)
                })
            end
        end
        if Command.Content.Server and Remote ~= nil then
            local ServerRet,Success = Remote:InvokeServer(Command.Name, table.unpack(Params))
            if ServerRet ~= nil then
                if not Success then
                    Failed = true;
                end
                Message(Thread, ContentFrame or Target, ServerRet)
            end
        end
        if not Failed then
            PostCommand(Thread,ContentFrame or Target, CommandToString)
        end
        return not Failed;
    else
        Message(Thread,ContentFrame or Target, {
            Content = Reason;
            ContentColor = Color3.new(1, 1, 1);
            BgColor = Color3.new(0.592156, 0.007843, 0.007843);
        })
    end
end
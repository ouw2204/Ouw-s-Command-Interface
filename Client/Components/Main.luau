local UserInputService = game:GetService("UserInputService")

local Faye = require(script.Parent.Parent.Packages.faye);
local Types = require(script.Parent.Parent.Packages._Index["prophetouw_faye@1.9.1"].faye.Types);
local InInfo = Faye.SpringInfo(.3,1,.5);
local OutInfo = Faye.Info(.125)
local margin = 15;

local BgColors = require(script.Parent.Parent.Utilities.BgColors)
local FgColors = require(script.Parent.Parent.Utilities.FgColors)
local Completers = require(script.Parent.Parent.Utilities.Completers)
local TransitionInfo = Faye.Info(.2)
local EditTransparency = .5;
local AutoCompleteHelper = require(script.Parent.Parent.Utilities.AutoCompleteHelper);
local OciUtility = require(script.Parent.Parent.Utilities.OciUtility);

return function (Target: Instance,Player: Player, CleranceLevel: number, Data: any, Close: () -> ())
    if Data == nil then
        Data = {
            {Name = "Give";
            Content = require(script.Parent.Parent.Parent.Commands.Give)}
        }
    end

    local Thread = Faye.new();
    local Content = {};
    local Focused = false;
    local Editting = Thread:Value();
    local Enabled = Thread:Value(false);
    local AutoFillHolder = Thread:Value(AutoCompleteHelper.Content);
    Enabled.Changed:Connect(function()
        AutoFillHolder:Refresh();
    end)

    local HolderFrame;
    local function DeleteBox(Entity: Types.FayeInstance)
        local pos = table.find(Content,Entity)
        if pos ~= nil and (pos ~= 1 or #Content >1) then
            table.remove(Content,pos)
            if Editting ~= nil then
                Editting:Reset()
            end
            Entity:Destroy();
            if Content[pos-1] ~= nil then
                pos -= 1;
                Editting:Set(Content[pos]);
                Content[pos].Instance.Box:CaptureFocus()
            end
            return true
        end
    end
    local CurrentAutoComplete = nil;
    local function UpdateEdit(Entity: Instance, BoxHolder: Types.FayeInstance)
        local EntityPosition = OciUtility.tf(Content,BoxHolder);
        table.clear(AutoCompleteHelper.Content);
        local NewLength = 0;
        if EntityPosition ~= nil then
            local CompleteFetched = (EntityPosition == 1 and Completers.Commands)
            if CompleteFetched ~= nil and CompleteFetched ~= false then
                CompleteFetched(Entity.Text, AutoCompleteHelper.Content,Data)
                OciUtility.tsort(AutoCompleteHelper.Content,OciUtility.sortFunction)
                NewLength = #AutoCompleteHelper.Content;
            end
        end

        if NewLength ~= AutoCompleteHelper.Max then
            Enabled:Set(not (NewLength == 0))
        end
        AutoCompleteHelper.Update(1,NewLength)
    end
    local function Edit(Entity: Instance, BoxHolder)
        if Entity == nil or Entity.Parent == nil then return end;
        local Bg = BgColors.EditColor;
        local Fg = FgColors.EditColor;
        Thread:LoadAnimation(Entity.Parent,{
            BackgroundTransparency = EditTransparency;
            BackgroundColor3 = Bg;
        },TransitionInfo):Play()
        Thread:LoadAnimation(Entity,{TextColor3 = Fg},TransitionInfo):Play()
    end
    local function EditEnded(Entity: Instance, BoxHolder, enterPressed: boolean?)
        if Entity == nil or Entity.Parent == nil then return end;
        local Bg = BgColors.Default;
        local Fg = FgColors.Default;
        Thread:LoadAnimation(Entity.Parent,{
            BackgroundTransparency = 0;
            BackgroundColor3 = Bg;
        },TransitionInfo):Play()
        Thread:LoadAnimation(Entity,{TextColor3 = Fg},TransitionInfo):Play()
        Enabled:Reset();
    end
    local Last = 0;
    local function CreateBox(Text: string?)
        local Thread: Types.Thread = HolderFrame.InnerThread or HolderFrame.Thread;
        local BoxHolder
        local Box: TextBox = Thread:Create "TextBox" {
            Name = "Box";
            Size = UDim2.new(1,0,.8,0);
            TextSize =  20;
            AnchorPoint = Vector2.new(.5,.5);
            Position = UDim2.fromScale(.5,.5);
            TextXAlignment = Enum.TextXAlignment.Center;
            TextYAlignment = Enum.TextYAlignment.Center;
            BackgroundTransparency = 1;
            Text =  Text;
            ClearTextOnFocus = false;
            TextColor3 = Color3.new(1,1,1);
            FontFace = Font.fromEnum(Enum.Font.SourceSansSemibold);
            [Thread:MethodSignaled("GetPropertyChangedSignal","Text")] = function(Entity: TextLabel)
                local New = #Entity.Text;
                if New == 0 and Last >=1 then
                    if DeleteBox(BoxHolder) then return end;
                end
                local Bounds = Entity.TextBounds;
                local ContentParentAbs = Entity.Parent.Parent.AbsoluteSize;
                local Size = (math.max(Bounds.X,10) + margin) /ContentParentAbs.X
                Thread:LoadAnimation(Entity.Parent,{Size = UDim2.fromScale(Size,1)},OutInfo):Play()
                Last = New
                UpdateEdit(Entity, BoxHolder)
            end;
            Focused = function(Entity)
                Focused = true;
                Editting:Set(BoxHolder);
                Edit(Entity,BoxHolder)
                UpdateEdit()
            end;
            FocusLost = function(Entity: TextBox, enterPressed: boolean)
                Focused = false;
                EditEnded(Entity,BoxHolder,enterPressed)
            end;
        };
        BoxHolder = Thread:Create "Frame" {
            Name = "TextBoxHolder";
            Size = UDim2.new(0,10 + margin,1,0);
            BackgroundTransparency = EditTransparency;
            BackgroundColor3 =  Color3.fromRGB(1,1,1);
            Box;
            Thread:Create "UICorner" {
                CornerRadius =  UDim.new(1)
            };
        }
        Thread:Configure(HolderFrame) {
            BoxHolder;
        }
        Last = 0;
        Box.Instance:CaptureFocus()
        --<
        table.insert(Content,BoxHolder)
        -->
    end
    
    --< Text Holder
    HolderFrame = Thread:Create "Frame" {
        Name = "ContentHolder";
        --Parent = Target;
        Size = Thread:Animation(UDim2.new(1,0,0,25),InInfo,{From = UDim2.new(1,0,0,9)});
        AnchorPoint = Vector2.new(.5,.5);
        OnClean = function(Thread)
            for _,v in pairs(Content) do
                Thread:Configure(v.Instance.Box) {
                    TextTransparency = Thread:Animation(1,OutInfo);
                }
            end
            return {
                Size = Thread:Animation(UDim2.new(1,0,0,0),OutInfo)
            };
        end;
        Position = UDim2.fromScale(.5,.5);
        BackgroundColor3 = Color3.fromRGB();
        BackgroundTransparency = 1;
        Thread:Create "UIListLayout" {
            Padding = UDim.new(0,5);
            HorizontalAlignment = Enum.HorizontalAlignment.Center;
            VerticalAlignment = Enum.VerticalAlignment.Center;
            FillDirection = Enum.FillDirection.Horizontal;
        };
    }
    -->

    --< Holder Frames
    Thread:Create "Frame" {
        Name = "AutoFillHolder";
        Parent = Target;
        Size = UDim2.fromScale(1,1);
        BackgroundTransparency = 1;
        ZIndex = 2;
        Thread:State(function(Grab,Thread)
            if Grab(Enabled) then
                return Thread:Create "Frame" {
                    
                }
            end
        end)
    };
    Thread:Create "Frame" {
        Size = UDim2.fromScale(1,1);
        Parent = Target;
        CleanDelay = OutInfo.Time;
        Name = "FrameHolder";
        HolderFrame;
        BackgroundTransparency = 1;
        Thread:Create "UIListLayout" {
            HorizontalAlignment = Enum.HorizontalAlignment.Center;
            VerticalAlignment = Enum.VerticalAlignment.Center;
        };
    };
    -->
    CreateBox()
    Thread:Connect(UserInputService.InputBegan,function(input, gameProcessedEvent)
        if input.KeyCode == Enum.KeyCode.Tab then
            local EdittingEntity = Editting:Get()
            if EdittingEntity ~= nil then
                if Focused then
                    local Pos = table.find(Content,Editting.Value)
                    EdittingEntity.Box:ReleaseFocus()
                    if Content[Pos + 1] ~= nil then
                        task.wait()
                        Content[Pos + 1].Instance.Box:CaptureFocus()
                    else
                        task.wait()
                        CreateBox()
                    end
                else
                    task.wait()
                    EdittingEntity.Box:CaptureFocus()
                end;
            end
        elseif input.KeyCode == Enum.KeyCode.Backspace then
            if Focused then
                local EdittingEntity = Editting:Get()
                if EdittingEntity ~= nil then
                    if EdittingEntity.Box.Text == "" and Last == 0 then
                        if DeleteBox(Editting.Value) then return end;
                    end
                end
            end
        end
    end)
    return function ()
        Thread:Destroy()
    end
end
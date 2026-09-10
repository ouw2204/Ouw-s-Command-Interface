local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Faye = require(ReplicatedStorage.Packages.faye);

local InInfo = Faye.SpringInfo(.3,1,.5);
local InInfoLinear = Faye.Info(.3);
local OutInfo = Faye.Info(.125)
local TxtChangeSize = Faye.Info(.05)
function skip()
    for i = 1,4 do
        RunService.PostSimulation:Wait()
    end
end
local margin = 8;
local MinTextBoxSize = 5;
local SuggestionOverscan = 4; -- suggestion rows kept rendered past the window, so there is always something to scroll into
local SuggestionBlindRows = 10; -- rows to render while the window has no measured height yet

local PerformCommand = require(script.Parent.Parent.PerformCommand)

local SelectedTextColor = Color3.new()
local SelectedColor = Color3.new(1,1,1);
local SelectedTransparency = 0;


local BgColors = require(script.Parent.Parent.ClientUtilities.BgColors)
local FgColors = require(script.Parent.Parent.ClientUtilities.FgColors)
local Suggestions = require(script.Parent.Parent.ClientUtilities.Relevant.Suggestions)
local TransitionInfo = Faye.Info(.2)
local EditTransparency = .35;
local SuggestionHelper = require(script.Parent.Parent.ClientUtilities.SuggestionHelper);
local OciUtility = require(script.Parent.Parent.ClientUtilities.OciUtility);
local SuggestionBars = require(script.Parent.SuggestionBars)
local EquippedFont = Font.new("rbxasset://fonts/families/SourceSansPro.json",Enum.FontWeight.SemiBold,Enum.FontStyle.Normal);

local emptyText = "";
local keybindstutorial = {
    [1] = {
        Key = "Tab",
        Value = "Next",
    },
    [2] = {
        Key = "Enter",
        Value = "Submit",
    },
    [3] = {
        Key = "Shift + Tab",
        Value = "Lose Focus",
    },
    [4] = {
        Key = "Shift + Tab while not focused",
        Value = "Recapture Focus",
    },
    --[[[2] = {
        Key = "Shift + Tab",
        Value = "Lose Focus",
    },]]
}
local FrameSize = 25;
local TextSize = FrameSize * .8;

local t = os.clock
local LostFocused = 0; -- keep track of how long ago the player lost focus
local FocusEnterEligibility = .25 -- how long after a lost focus does pressing enter regain it;

local function updateSize(BoxHolder: Faye.FayeInstance)
    if BoxHolder == nil or BoxHolder.Instance == nil or BoxHolder.Instance.Parent == nil then return end;
    local Thread = BoxHolder.InnerThread or BoxHolder.Thread
    local BoxBounds = BoxHolder.Instance.Box.TextBounds;
    local SuggestionBounds = BoxHolder.Instance.Suggestion.TextBounds;
    local BoundChosen = math.max(BoxBounds.X,SuggestionBounds.X)
    local Entity = BoxHolder.Instance

    Thread:LoadAnimation(Entity,{Size = UDim2.new(0,math.max(BoundChosen,MinTextBoxSize) + margin,1,0)},TxtChangeSize):Play()
end

return function (Target: Instance,Data: any,ToggleKey: Enum.KeyCode, ToggleAmount: number)
    if Data == nil then
        Data = {
            --[[{Name = "Give";
            Content = require(script.Parent.Parent.Parent.Commands.Give)};]]
        }
    end
    if ToggleKey ~= nil and ToggleAmount ~= nil then
        --[[keybindstutorial[5] = {Value = "Lose Focus", Key = ToggleKey.Name.." + Shift"};
        keybindstutorial[6] = {Value = "Recapture Focus", Key = ToggleKey.Name.." + Shift while not focused"};]]
        keybindstutorial[5] = {Value = "Close", Key = ToggleKey.Name.. " x"..tostring(ToggleAmount)};
    end;
    local Thread = Faye.new();
    local Content = {};
    local Focused = false;
    local Editting = Thread:Value();
    local Enabled = Thread:Value(false);
    local ACHolder = Thread:Value(SuggestionHelper.Content);
    local ACPosiiton = Thread:Value();
    local ACSize = Thread:Value();
    local SliderPosition = Thread:Value(1);
    
    local updateNewSliderPosition = function(new)
        local EdittingEntity = Editting:Get()
        if EdittingEntity ~= nil then
            local Ch = OciUtility.extractValue(ACHolder.Value[new])
            if Ch ~= nil then
                EdittingEntity.Suggestion.Text = Ch;
            else
                EdittingEntity.Suggestion.Text = emptyText;
            end
        end
    end
    SliderPosition.Changed:Connect(updateNewSliderPosition)

    --< Lazy loading
    --< Only enough suggestions to fill the window(plus a little to scroll into) get rendered.
    --< Scrolling or arrowing toward the end pulls the next screenful in. Dropping Pending is
    --< what stops the loading, which a new list, a command change and a clean all do.
    local ACFrame = nil; -- the frame the suggestion list sits in, assigned further down
    local Pending = nil; -- the full filtered list, nil once there is nothing left to render
    local PendingFrom = 1; -- next entry of Pending that still needs a row
    local Loading = false;
    local function StopLazyLoad()
        Pending = nil;
        PendingFrom = 1;
    end
    --< How many rows the window can show, plus the overscan.
    local function WindowRows()
        local Height = (ACFrame ~= nil and ACFrame.Instance ~= nil and ACFrame.Instance.AbsoluteSize.Y) or 0;
        if Height <= 0 then
            return SuggestionBlindRows;
        end
        return math.ceil(Height/FrameSize) + SuggestionOverscan;
    end
    --< Renders out of Pending until the list holds Total rows, or until Pending runs dry.
    --< Total defaults to one more screenful on top of what is already up.
    local function LoadUpTo(Total: number?)
        if Pending == nil or Loading or not Thread.IsActive then return end;
        local Rendered = SuggestionHelper.Content;
        if Total == nil then
            Total = #Rendered + WindowRows();
        end
        Loading = true;
        local Refresh = nil;
        while PendingFrom <= #Pending and #Rendered < Total do
            local v = Pending[PendingFrom]
            PendingFrom += 1;
            if SuggestionHelper.IndexOf(v) == nil then
                ACHolder += v;
                Refresh = true;
            end
        end
        if PendingFrom > #Pending then
            StopLazyLoad();
        end
        Loading = false;
        SuggestionHelper.Update(1,#Rendered)
        if Refresh then
            updateNewSliderPosition(SuggestionHelper.Position)
        end
        return Refresh;
    end
    --< Arrowing down toward the last rendered row pulls the next screenful in, so the
    --< slider never runs out of list while there is still something pending.
    SliderPosition.Changed:Connect(function(new)
        if Pending == nil or new + SuggestionOverscan < #SuggestionHelper.Content then return end;
        LoadUpTo()
    end)
    -->

    local HolderFrame;
    local function DeleteBox(Entity: Faye.FayeInstance)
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
    local CurrentCommand = nil;
    local function GetCommandstring()
        local Captured = {};

        local ContentAmount = #Content;
        if ContentAmount >1 then
            for i = 2,ContentAmount do
                Captured[i-1] = Content[i].Instance.Box.Text;
            end
        end
        return Captured;
    end
    local DoCommand = function ()
        local Captured = GetCommandstring();
        if PerformCommand(Thread, Target, CurrentCommand,Captured) then
            for i = #Content,2,-1 do
                Content[i]:Destroy();
                Content[i] = nil;
            end
            Content[1].Instance.Suggestion.Text = emptyText;
            Content[1].Instance.Box.Text = emptyText;
            Editting.Value = Content[1];
            Content[1].Instance.Box:CaptureFocus();
            --updateSize( Content[1])
            return true
        end
    end
    local LastPosition = nil;
    local function UpdateEdit(Entity: TextBox, BoxHolder: Faye.FayeInstance)
        --< whatever list was still streaming in belongs to the previous text
        StopLazyLoad();
        -->
        local EntityPosition = OciUtility.tf(Content,BoxHolder);
        local NewLength = 0;
        if EntityPosition ~= nil then
            local CompleteFetched = (EntityPosition == 1 and Suggestions.Commands) or nil;
            
            if CompleteFetched == nil and CurrentCommand ~= nil then
                local Fetch = CurrentCommand.Content.Keys[EntityPosition-1];
                if Fetch ~= nil then
                    if Fetch.Suggester ~= nil then
                        CompleteFetched = Fetch.Suggester;
                    elseif Fetch.Type ~= nil and Suggestions[Fetch.Type] then
                        CompleteFetched = Suggestions[Fetch.Type]
                    end
                end
            end
            if CompleteFetched ~= nil and CompleteFetched ~= false then
                local Suggestions,Sort,Priorities
                if typeof(CompleteFetched) == "table" then
                    Suggestions = CompleteFetched
                else
                    Suggestions,Sort,Priorities = CompleteFetched(GetCommandstring(),Data)
                end
                local List = {};
                local MatchInfo = nil;
                if List ~= nil and Suggestions ~= nil then
                    MatchInfo = SuggestionHelper.Result(Entity.Text,List,Suggestions)
                end
                if Sort then
                    SuggestionHelper.Sort(List,MatchInfo,Priorities)
                end
                NewLength = (List ~= nil and #List) or 0;
                SuggestionHelper.Position = SliderPosition.Value;
                
                local Refresh = nil;
                if List ~= nil and Thread.IsActive then
                    --< Keep the rows that still line up with the new list, drop the rest.
                    --< Walking backwards means a removal never shifts a row that is still to
                    --< be checked, so what survives is exactly the front of List. Only a
                    --< windowful is ever up, so a rebuild costs a windowful at worst.
                    local Rendered = SuggestionHelper.Content;
                    for i = #Rendered,1,-1 do
                        if not Thread.IsActive then continue end;
                        if Rendered[i] ~= List[i] then
                            ACHolder -= Rendered[i];
                            Refresh = true;
                        end
                    end;
                    -->
                    --< a windowful now, the rest waits until it gets scrolled toward
                    Pending = List;
                    PendingFrom = #Rendered + 1;
                    if LoadUpTo(WindowRows()) then
                        Refresh = true;
                    end
                    -->
                end
                if not Thread.IsActive then return end;
                SuggestionHelper.Update(1,#SuggestionHelper.Content)
                local NewPos = SuggestionHelper.Position;
                SliderPosition:Set(NewPos)
                if LastPosition ~= EntityPosition then
                    Enabled:Refresh()
                end
                if Refresh then
                    updateNewSliderPosition(SuggestionHelper.Position)
                end
            end
        end
        local EnabledNew = not (NewLength == 0)
        if EnabledNew then
            
            local AbsPos,AbsSize = Entity.AbsolutePosition, Entity.AbsoluteSize;
            local x = AbsPos.X + AbsSize.X/2
            local Diff = (ACPosiiton.Value == nil and 10) or math.abs(x-ACPosiiton.Value.X.Offset)
            if Diff >2 then
                local xAdd = FrameSize/2 + 5
                ACPosiiton:Set(UDim2.new(0,x,.5,xAdd))
                ACSize:Set(UDim2.new(1,0,.5,- xAdd))
            end
            
        end;
        LastPosition = EntityPosition;
        Enabled:Set(EnabledNew)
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
        
        --< reset suggestion text
        if enterPressed and Entity.Parent.Suggestion.Text ~= emptyText then
            Entity.Text = Entity.Parent.Suggestion.Text;
        end
        Entity.Parent.Suggestion.Text = "";
        --> 

        --< set current command
        local Position = OciUtility.tf(Content,BoxHolder);
        local newCurrentCommand = nil;
        if Position ~= nil and Position == 1 then
            for _,v in pairs(Data) do
                if v.Name:lower() == Entity.Text:lower() then
                    newCurrentCommand = v;
                end
            end
        elseif Position ~= nil and Position >1 then
            newCurrentCommand = CurrentCommand;
        end
        if CurrentCommand ~= newCurrentCommand then
            CurrentCommand = newCurrentCommand;
        end
        -->


        --< suggestion enabled?
        StopLazyLoad();
        OciUtility.tc(ACHolder.Value);
        SuggestionHelper.Reindex();
        Enabled:Reset();
        -->

        --< final enter pressed
        if enterPressed and CurrentCommand ~= nil then
            if DoCommand() then return end;
        end
        -->

        --< EndAnim
        local Bg = BgColors.Default;
        local Fg = FgColors.Default;
        local Transparency = 0;
        if CurrentCommand ~= nil and Position > 1 then
            local Key = CurrentCommand.Content.Keys[Position-1]
            if Key ~= nil and not (Key.Required == true) then
                Transparency = .25;
            end
        end
        Thread:LoadAnimation(Entity.Parent,{
            BackgroundTransparency = Transparency;
            BackgroundColor3 = Bg;
        },TransitionInfo):Play()
        Thread:LoadAnimation(Entity,{TextColor3 = Fg},TransitionInfo):Play()
        -->
    end
    local GlobalLast = 0;
    local function CreateBox(Text: string?)
        local Last = (Text ~= nil and #Text) or 0
        GlobalLast = Last;
        local Thread: Faye.Thread = HolderFrame.InnerThread or HolderFrame.Thread;
        local BoxHolder
        
        local Box = Thread:Create "TextBox" {
            Name = "Box";
            Size = UDim2.new(1,-margin,.8,0);
            TextSize =  TextSize;
            AnchorPoint = Vector2.new(.5,.5);
            Position = UDim2.fromScale(.5,.5);
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            BackgroundTransparency = 1;
            Text = Text;
            FontFace = EquippedFont;
            ClearTextOnFocus = false;
            TextColor3 = Color3.new(1,1,1);
            [Thread:GetSignal("GetPropertyChangedSignal","Text")] = function(Entity: TextLabel)
                local New = #Entity.Text;
                if not Focused then Last = New return end;
                if New == 0 and Last >=1 then
                    if DeleteBox(BoxHolder) then return end;
                elseif New-Last >2 then
                    local PastedString = string.sub(Entity.Text,Last+1,New)
                    local Splits = OciUtility.splitString(PastedString)
                    
                    
                    Entity.Text = string.sub(Entity.Text,0,Last) .. Splits[1]
                    New = #Entity.Text;
                    local splitsCount = #Splits
                    if splitsCount >1 then
                        for i = 2,splitsCount do
                            CreateBox(Splits[i])
                        end
                        Last = New;
                        updateSize(BoxHolder)
                        return
                    end
                    
                end
                GlobalLast = New;
                updateSize(BoxHolder)
                Last = New;
                UpdateEdit(Entity,BoxHolder)
            end;
            Focused = function(Entity)
                Focused = true;
                Editting:Set(BoxHolder);
                Edit(Entity,BoxHolder)
                UpdateEdit(Entity,BoxHolder)
                updateNewSliderPosition(SuggestionHelper.Position)
                Last = #Entity.Text;
                GlobalLast = Last;
            end;
            FocusLost = function(Entity: TextBox, enterPressed: boolean)
                Focused = false;
                LostFocused = t();
                EditEnded(Entity,BoxHolder,enterPressed)
            end;
        };
        BoxHolder = Thread:Create "Frame" {
            Name = "TextBoxHolder";
            Size = UDim2.new(0,10 + margin,1,0);
            BackgroundTransparency = EditTransparency;
            BackgroundColor3 =  Color3.fromRGB(1,1,1);
            Box;
            Thread:Create "TextLabel" {
                Name = "Suggestion";
                ZIndex = -1;
                TextColor3 = FgColors.EditColor;
                TextTransparency =  .5;
                TextXAlignment =  Enum.TextXAlignment.Left;
                Size = UDim2.new(1,-margin,.8);
                AnchorPoint = Vector2.new(.5,.5);
                Position = UDim2.fromScale(.5,.5);
                BackgroundTransparency = 1;
                TextSize =  TextSize;
                FontFace = EquippedFont;
                [Thread:GetSignal("GetPropertyChangedSignal","Text")] = function()
                    updateSize(BoxHolder)
                end;
            };
            Thread:Create "UICorner" {
                CornerRadius =  UDim.new(1)
            };
        }
        Thread:Configure(HolderFrame) {
            BoxHolder;
        }
        --Last = 0;
        Box.Instance:CaptureFocus()
        --<
        table.insert(Content,BoxHolder)
        -->
        UpdateEdit(Box.Instance,BoxHolder)
        updateSize(BoxHolder)
    end
    
    --< Text Holder
    HolderFrame = Thread:Create "Frame" {
        Name = "ContentHolder";
        --Parent = Target;
        Size = Thread:Animation(UDim2.new(1,0,0,FrameSize),InInfo,{From = UDim2.new(1,0,0,9)});
        AnchorPoint = Vector2.new(.5,.5);
        OnClean = function(Thread)
            for _,v in pairs(Content) do
                --< the boxes may already be gone by the time the holder cleans
                local Box = (v ~= nil and v.Instance ~= nil and v.Instance:FindFirstChild("Box")) or nil;
                if Box == nil then continue end;
                -->
                Thread:Configure(Box) {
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

    --< Main UI / Frames

    --< Holder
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
    CreateBox()
    -->
    Thread:Create "Frame" {
        Parent = Target;
        Size = UDim2.fromOffset(100,20);
        AnchorPoint = Vector2.new(1,1);
        Position = UDim2.new(1,-7,1,-7);
        BackgroundTransparency = 1;
        CleanDelay = OutInfo.Time;
        Thread:Create "UIListLayout" {
            Padding = UDim.new(0,2);
            HorizontalAlignment = Enum.HorizontalAlignment.Right;
            VerticalAlignment = Enum.VerticalAlignment.Bottom;
        },
        Thread:Iterate(keybindstutorial,function(index,value)
            return Thread:Create "Frame" {
                Size = Thread:Animation(UDim2.new(1,0,0,20),InInfo,{From = UDim2.new(.7,0,0,20*.7)});
                OnClean = function(Tr)
                    return {
                        Size = Tr:Animation(UDim2.new(1 * .7,0,0,20 * .7),OutInfo)
                    }
                end;
                BackgroundTransparency = 1;
                Thread:Create "UIListLayout" {
                    HorizontalAlignment = Enum.HorizontalAlignment.Right;
                    VerticalAlignment = Enum.VerticalAlignment.Center;
                    FillDirection = Enum.FillDirection.Horizontal;
                    SortOrder = Enum.SortOrder.Name;
                    Padding = UDim.new(0,3)
                },
                Thread:Create "TextLabel" {
                    Name = "2Key";
                    Size = UDim2.fromScale(1,1);
                    TextXAlignment = Enum.TextXAlignment.Center;
                    TextYAlignment = Enum.TextYAlignment.Center;
                    Text = value.Key;
                    TextTransparency = Thread:Animation(0,InInfoLinear,{From = 1});
                    BackgroundTransparency = Thread:Animation(0,InInfoLinear,{From = 1});
                    TextSize = 18;
                    TextColor3 = Color3.new();
                    Font = Enum.Font.SourceSansBold;
                    Thread:Create "UICorner" {
                        CornerRadius = UDim.new(.35);
                    },
                    OnClean = function(Thread)
                        return {
                            TextTransparency = Thread:Animation(1,OutInfo);
                            BackgroundTransparency = Thread:Animation(1,OutInfo)
                        }
                    end;
                    function (Entity)
                        Entity.Size = UDim2.fromScale( (Entity.TextBounds.X + 5) /Entity.Parent.AbsoluteSize.X,1)
                    end
                };
                Thread:Create "TextLabel" {
                    Name = "1Value";
                    Size = UDim2.fromScale(1,1);
                    TextXAlignment = Enum.TextXAlignment.Center;
                    TextYAlignment = Enum.TextYAlignment.Center;
                    Text = value.Value;
                    TextSize = 18;
                    TextTransparency = Thread:Animation(0,InInfoLinear,{From = 1});
                    BackgroundTransparency = Thread:Animation(.3,InInfoLinear,{From = 1});
                    BackgroundColor3 = Color3.new();
                    TextColor3 = Color3.new(1,1,1);
                    Font = Enum.Font.SourceSans;
                    Thread:Create "UICorner" {
                        CornerRadius = UDim.new(.35);
                    },
                    OnClean = function(Thread)
                        return {
                            TextTransparency = Thread:Animation(1,OutInfo);
                            BackgroundTransparency = Thread:Animation(1,OutInfo)
                        }
                    end;
                    function (Entity)
                        Entity.Size = UDim2.fromScale( (Entity.TextBounds.X + 15) /Entity.Parent.AbsoluteSize.X,1)
                    end
                }
            }
        end)
    };
    --< Suggestion
    ACFrame = Thread:Create "Frame" {
        Name = "ACHolder";
        Parent = Target;
        Size = Thread:Animation(ACSize,TransitionInfo), --UDim2.fromScale(1,.5);
        Position = Thread:Animation(ACPosiiton,TransitionInfo);
        AnchorPoint = Vector2.new(.5);
        BackgroundTransparency = 1;
        ZIndex = 2;
        Thread:State(function(Grab,Thread)
            if Grab(Enabled) then
                local SelectedSpace = Thread:Space(function(Entity,Color,TextColor,Transparency)
                    local Position = SuggestionHelper.IndexOf(Entity)
                    if SliderPosition:Compare(Position) then
                        Color:Set(SelectedColor)
                        Transparency:Set(SelectedTransparency)
                        TextColor:Set(SelectedTextColor)
                    else
                        Transparency:Reset();
                        TextColor:Reset();
                        Color:Reset();
                    end
                end)
                SelectedSpace:Connect(ACHolder.Changed)
                SelectedSpace:Connect(SliderPosition.Changed)
                local Space = Thread:Space(function(EqNumb: Faye.Value, Item: string)
                    local New = 0;
                    local Position = SuggestionHelper.IndexOf(Item)
                    if Position == 1 and Position == SuggestionHelper.Max then
                        New = 1;
                    elseif Position == 1 then
                        New = 2;
                    elseif Position == SuggestionHelper.Max then
                        New = 3;
                    end
                    if EqNumb.Value ~= New then
                        EqNumb:Set(New)
                    end
                end)
                Space:Connect(ACHolder.Changed)
                --< While the rows don't overflow the window there is nothing to scroll
                --< toward, so top the list up to a windowful. Asking for an absolute total
                --< rather than one screenful more matters here, the window fires this on
                --< every frame of its opening animation.
                local function FillWindow(Entity: ScrollingFrame)
                    if Entity == nil or Entity.AbsoluteCanvasSize.Y > Entity.AbsoluteWindowSize.Y then return end;
                    LoadUpTo(WindowRows())
                end
                return Thread:Create "ScrollingFrame" {
                    
                    Size = UDim2.new(1,0,1,0);
                    BackgroundTransparency = 1;
                    ScrollBarThickness = 0;
                    BorderSizePixel = 0;
                    --< scrolled within an overscan of the bottom, pull the next screenful in
                    [Thread:GetSignal("GetPropertyChangedSignal","CanvasPosition")] = function(Entity)
                        local Window = Entity.AbsoluteWindowSize.Y;
                        if Entity.CanvasPosition.Y + Window >= Entity.AbsoluteCanvasSize.Y - FrameSize * SuggestionOverscan then
                            LoadUpTo()
                        end
                    end;
                    --< the window itself grew(it animates open), it may need more rows now
                    [Thread:GetSignal("GetPropertyChangedSignal","AbsoluteSize")] = FillWindow;
                    -->
                    Thread:Create "UIListLayout" {
                        HorizontalAlignment = Enum.HorizontalAlignment.Center;
                        SortOrder = Enum.SortOrder.LayoutOrder;
                        --< changed
                        [Thread:GetSignal("GetPropertyChangedSignal","AbsoluteContentSize")] = function(Entity)
                            local Change = {};
                            local HighestScale = 0;
                            local ContentSize = Entity.AbsoluteContentSize
                            for _,v in (Entity.Parent:GetChildren()) do
                                if not v:IsA("Frame") then continue end;
                                local Bounds = 0
                                local TxtBounds
                                if v.List:FindFirstChild("TxtHolder") ~= nil then
                                    TxtBounds = v.List.TxtHolder.TextBounds.X;
                                    Bounds += TxtBounds;
    
                                end
                                if v.List:FindFirstChild("ImgHolder") ~= nil then
                                    Bounds += v.List.ImgHolder.AbsoluteSize.X
                                end
                                local NewScale = (Bounds + 10)/Entity.Parent.AbsoluteSize.X
                                if HighestScale < NewScale then
                                    HighestScale = NewScale;
                                end
                                OciUtility.tins(Change,{v,TxtBounds})
                            end
                            for _,v in Change do
                                local Size = v[1].Size;
                                v[1].Size = UDim2.new(HighestScale,Size.X.Offset,Size.Y.Scale,Size.Y.Offset)
                                if v[2] ~= nil then
                                    v[1].List.TxtHolder.Size = UDim2.fromScale(v[2]/v[1].AbsoluteSize.X,1)
                                end
                            end
                            Entity.Parent.CanvasSize = UDim2.new(0,ContentSize.X,0,ContentSize.Y)
                            FillWindow(Entity.Parent)
                        end
                        -->
                    };
                    Thread:AdvancedIterate(ACHolder,function(_,Value,Thread)
                        local EqNumb = Thread:Value(0);
                        Space:Add({EqNumb,Value},Thread):Call()
                        local Color = Thread:Value(Color3.new(0,0,0));
                        local TextColor = Thread:Value(Color3.new(1,1,1));
                        local Transparency = Thread:Value(EditTransparency)
                        SelectedSpace:Add({Value,Color,TextColor,Transparency},Thread):Call()
                        local Txt;
                        local Img;
                        if Value ~= nil then
                            if typeof(Value) == "table" then
                                Txt = Value.Text;
                                Img = Value.Image;
                            else
                                Txt = Value;
                            end
                        end
                        local ContentName = OciUtility.extractValue(Value);
                        if Txt ~= nil or Img ~= nil then
                            return Thread:Create "Frame" {
                                Name = ContentName;
                                AnchorPoint = Vector2.new(.5,0);
                                Position = UDim2.fromScale(.5,0);
                                Size = UDim2.new(1,0,0,FrameSize);
                                BackgroundTransparency = 1;
                                Thread:Create("Frame") {
                                    Name = "List";
                                    ZIndex = 2;
                                    Size = UDim2.fromScale(1,1);
                                    BackgroundTransparency = 1;
                                    Thread:Create "UIListLayout" {
                                        FillDirection = Enum.FillDirection.Horizontal;
                                        HorizontalAlignment = Enum.HorizontalAlignment.Center;
                                        VerticalAlignment = Enum.VerticalAlignment.Center;
                                        Name = "List";
                                    },
                                    function()
                                        if Txt ~= nil then
                                            return Thread:Create "TextLabel" {
                                                ZIndex = 2;
                                                Size = UDim2.fromScale(1,.8);
                                                AnchorPoint = Vector2.new(.5,.5);
                                                --BackgroundColor3 = BrickColor.random().Color;
                                                BackgroundTransparency = 1;
                                                TextColor3 = TextColor;
                                                FontFace = EquippedFont;
                                                Position = UDim2.fromScale(.5,.5);
                                                TextScaled = false;
                                                TextSize = FrameSize * .8;
                                                TextTransparency = 0;
                                                Text = Txt;
                                                Name = "TxtHolder";
                                                OnClean = function()
                                                    return {
                                                        TextTransparency = Thread:Animation(1,OutInfo)
                                                    }
                                                end;
                                                
                                            };
                                        end
                                    end,
                                    function()
                                        if Img ~= nil then
                                            return Thread:Create "ImageLabel" {
                                                Name = "ImgHolder";
                                                Size = UDim2.fromScale(.95,.95);
                                                Instance.new("UIAspectRatioConstraint");
                                                --BackgroundColor3 = BrickColor.random().Color;
                                                BackgroundTransparency = 1;
                                                Image = Img;
                                                function(Entity)
                                                    if Value.CornerRadius ~= nil then
                                                        local CR = Instance.new("UICorner");
                                                        CR.CornerRadius = Value.CornerRadius;
                                                        CR.Parent = Entity;
                                                    end
                                                end
                                            }
                                        end
                                    end

                                },
                                
                                function ()
                                    return Thread:Create "CanvasGroup" {
                                        Name = "Bg";
                                        AnchorPoint = Vector2.new(.5,.5);
                                        Position = UDim2.fromScale(.5,.5);
                                        Size = UDim2.fromScale(1,1);
                                        GroupTransparency = Transparency;
                                        BackgroundTransparency = 1;
                                        GroupColor3 = Color;

                                        Thread:State(function(Grab,Thread)
                                            local NewV = Grab(EqNumb)
                                            local Eq = nil;
                                            if NewV == 1 then
                                                Eq = SuggestionBars.Both;
                                            elseif NewV == 2 then
                                                Eq = SuggestionBars.First;
                                            elseif NewV == 3 then
                                                Eq = SuggestionBars.Last;
                                            else
                                                Eq = SuggestionBars.Center
                                            end
                                            if Eq ~= nil then
                                                return Eq(Thread, InInfo, InInfoLinear,OutInfo)
                                            end
                                        end)
                                    }
                                end
                            }
                        end
                    end)
                }
            end
            return;
        end)
    };
    --> Main UI / Frames


    --< user input
    local CurrentHoldingStatus = nil;
    local CurrentHoldingId = nil;
    local function configerHold()
        local HoldingUp = UserInputService:IsKeyDown(Enum.KeyCode.Up)
        local HoldingDown = UserInputService:IsKeyDown(Enum.KeyCode.Down)
        local NewStatus = (HoldingUp and "Up") or (HoldingDown and "Down") or nil;
        if NewStatus == CurrentHoldingStatus then return end;
        CurrentHoldingStatus = NewStatus;
        CurrentHoldingId = (CurrentHoldingId or 0) + 1;
        if NewStatus == nil then return end;
        local Id = CurrentHoldingId;
        local Direction = (NewStatus == "Up" and -1) or 1;
        task.spawn(function()
            task.wait(.35)
            while CurrentHoldingId == Id do
                if Direction == -1 then
                    if SliderPosition.Value <= SuggestionHelper.Min then
                        SliderPosition:Set(SuggestionHelper.Max)
                    else
                        SliderPosition -= 1;
                    end
                else
                    if SliderPosition.Value >= SuggestionHelper.Max then
                        SliderPosition:Set(SuggestionHelper.Min)
                    else
                        SliderPosition += 1;
                    end
                end
                task.wait(.05)
            end
        end)
    end
    local function Keydown(input: InputObject, gameProcessedEvent: boolean,NoReset: boolean?)
        if input.KeyCode == Enum.KeyCode.Tab then
            local EdittingEntity: {Box: TextBox} = Editting:Get()
            if EdittingEntity ~= nil then
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    --skip()
                    if Focused then
                        EdittingEntity.Box:ReleaseFocus()
                    else
                        skip()
                        EdittingEntity.Box:CaptureFocus()
                    end
                else
                    if Focused then
                        local Pos = table.find(Content,Editting.Value)
                        EdittingEntity.Box:ReleaseFocus()
                        if EdittingEntity.Suggestion.Text ~= emptyText and EdittingEntity.Suggestion.Text ~= EdittingEntity.Box.Text then
                            EdittingEntity.Box.Text = EdittingEntity.Suggestion.Text;
                            EdittingEntity.Suggestion.Text = emptyText;
                        end
                        
                        if Content[Pos + 1] ~= nil then
                            skip();
                            Content[Pos + 1].Instance.Box:CaptureFocus()
                        else
                            skip()
                            if CurrentCommand ~= nil and #CurrentCommand.Content.Keys == #Content -1 then
                                --Perform command   
                                DoCommand()
                            return end;
                            Editting:Reset();
                            CreateBox()
                        end
                    else
                        skip()
                        EdittingEntity.Box:CaptureFocus()
                    end;
                    
                end
            end
        elseif input.KeyCode == Enum.KeyCode.Return and os.clock() - LostFocused >= FocusEnterEligibility and not gameProcessedEvent then
            local EdittingEntity = Editting:Get()
            if EdittingEntity ~= nil and not Focused then
                skip()
                EdittingEntity.Box:CaptureFocus()
            end
        elseif input.KeyCode == Enum.KeyCode.Backspace then
            if Focused then
                local EdittingEntity = Editting:Get()
                if EdittingEntity ~= nil then
                    if EdittingEntity.Box.Text == "" and GlobalLast == 0 then
                        if DeleteBox(Editting.Value) then return end;
                    end
                end
            end
        elseif input.KeyCode == Enum.KeyCode.Up then
            if not Focused then return end;
            if SliderPosition.Value <= SuggestionHelper.Min then
                SliderPosition:Set(SuggestionHelper.Max)
            else
                SliderPosition -= 1;
            end
            configerHold();
        elseif input.KeyCode == Enum.KeyCode.Down then
            if not Focused then return end;
            if SliderPosition.Value >= SuggestionHelper.Max then
                SliderPosition:Set(SuggestionHelper.Min)
            else
                SliderPosition += 1;
            end
            configerHold()
        --[[elseif input.KeyCode == ToggleKey then
            local EdittingEntity = Editting:Get()
            if EdittingEntity == nil then return end;
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                if Focused then
                    EdittingEntity.Box:ReleaseFocus();
                else
                    skip()
                    EdittingEntity.Box:CaptureFocus();
                end
                return
            end]]
        end
    end
    Thread:Connect(UserInputService.InputEnded,function(Input: InputObject)
        if Input.KeyCode == Enum.KeyCode.Up or Input.KeyCode == Enum.KeyCode.Down then
            configerHold()
        end
    end)
    Thread:Connect(UserInputService.InputBegan,Keydown)
    --> user input


    return function ()
        Thread:Destroy()
    end
end
local Types = require(script.Parent.Parent.Parent.Packages._Index["mountaindouw_faye@2.0.6"].faye.FayeTypes);
local OCiTypes = require(script.Parent.Parent.Parent.ClientUtilities.OCITypes)
local PackagesFolder = script.Parent.Parent.Parent.Packages;
local Faye = require(PackagesFolder.faye)
local TextPlus = require(PackagesFolder.textplus)


local InInfo = Faye.SpringInfo(.3,1,.5);
local InInfoLinear = Faye.Info(.3);
local OutInfo = Faye.Info(.125)
local CornerRadius = UDim.new(.15);

return function (ImportedThread: Types.Thread, Target: Frame, Content: OCiTypes.msgType)
    Target = (Target:FindFirstChild("Content")) or Target;
    local Thread = ImportedThread:Extend();
    local txt = TextPlus.new(Content.Content,{
        Scale = 1;
        XAlignment = Enum.TextXAlignment.Center;
        YAlignment = Enum.TextYAlignment.Center;
        Color = Content.ContentColor;
        Style = "Wiggle";
        Amplitude = .6;
        Speed = 7;
        StrokeTransparency = .75;
        UseCanvas = true;
        Chunks = 4;
    });
    local canvas;
    local BgFrame = Thread:Create "Frame" {
        Parent = Target;
        Size = UDim2.new(1,0,0,25);
        CleanDelay = OutInfo.Time;
        BackgroundTransparency = 1;
        Thread:Create("Frame") {
            Name = "Holder";
            Size = Thread:Animation(UDim2.new(1,16,1),InInfo,{From = UDim2.fromScale(.7,.7)});
            AnchorPoint = Vector2.new(.5,.5);
            Position = UDim2.fromScale(.5,.5);
            ZIndex = -1;
            BackgroundColor3 = Content.BgColor;
            BackgroundTransparency = Thread:Animation(.1,InInfoLinear,{From = 1});
            Thread:Create "UICorner" {
                CornerRadius = CornerRadius;
            };
            Thread:Create "UIGradient" {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0,.25);
                    NumberSequenceKeypoint.new(1,1);
                });
                Rotation = -90;
            };
            OnClean = function(Thread)
                if canvas ~= nil then
                    Thread:Configure(canvas) {
                        GroupTransparency = Thread:Animation(1,OutInfo)
                    }
                end
                return {
                    BackgroundTransparency = Thread:Animation(1,OutInfo)
                }
            end;
            Thread:Create "Frame" {
                Size = UDim2.new(1,-4,1,-4);
                Thread:Create "UICorner" {
                    CornerRadius = CornerRadius;
                };
                AnchorPoint = Vector2.new(.5,.5);
                Position = UDim2.fromScale(.5,.5);
                BackgroundTransparency = Thread:Animation(.1,InInfoLinear,{From = 1});
                ZIndex = -2;
                BackgroundColor3 = Color3.new(.2,.2,.2);
                Thread:Create "UIGradient" {
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0,.25);
                        NumberSequenceKeypoint.new(1,1);
                    });
                    Rotation = 90;
                };
                OnClean = function(Thread)
                    return {
                        BackgroundTransparency = Thread:Animation(1,OutInfo)
                    }
                end;
            }
        };
        
    }
    local Size = txt:GetContentSize(BgFrame.Instance)
    Thread:Configure(BgFrame) {
        Size = UDim2.fromOffset(Size.X,Size.Y)
    }
    local _
    _, canvas = txt:Play(BgFrame.Instance)
    
    task.delay(5,function()
        if Thread.IsActive then
            Thread:Destroy()
        end
    end)
end
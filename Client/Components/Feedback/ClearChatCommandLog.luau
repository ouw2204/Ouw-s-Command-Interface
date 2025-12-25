local Types = require(script.Parent.Parent.Parent.Packages._Index["mountaindouw_faye@2.0.6"].faye.FayeTypes);
local Faye = require(script.Parent.Parent.Parent.Packages.faye);
local EquippedFont = Font.new("rbxasset://fonts/families/SourceSansPro.json",Enum.FontWeight.SemiBold,Enum.FontStyle.Normal);
local CornerRadius = UDim.new(1)

local Transition = Faye.Info(.2);

return function (Target: Instance,Thread: Types.Thread)
    if Thread == nil then Thread = Faye.new() end;
    local BgColor = Thread:Value(Color3.new(.5,0,0));
    local FgColor = Thread:Value(Color3.new(1,.7,.7))
    local StrokeTransprency = Thread:Value(.75)
    local StrokeColor = Thread:Value(Color3.new(1,1,1))
    local BgTrans = Thread:Value(.45);

    local In = false;
    local function updIn()
        if In == true then
            StrokeColor:Set(Color3.new())
            BgColor:Set(Color3.new(1,1,1));
            FgColor:Set(Color3.new())
            StrokeTransprency:Set(.9);
            BgTrans:Set(0);
        else
            BgTrans:Reset()
            StrokeTransprency:Reset()
            StrokeColor:Reset()
            BgColor:Reset();
            FgColor:Reset()
        end
    end

    Thread:Create "TextButton" {
        Parent = Target;
        Size = UDim2.new(1,0,0,25);
        AutoButtonColor = false;
        BackgroundColor3 = Thread:Animation(BgColor,Transition),
        Thread:Create "UICorner" {
            CornerRadius = CornerRadius
        },
        MouseEnter = function()
            In = true;
            updIn()
        end,
        MouseLeave = function()
            In = false;
            updIn()
        end,
        MouseButton1Click = function()
            Thread:Destroy()
        end,
        BackgroundTransparency = Thread:Animation(BgTrans,Transition, {From = 1});
        OnClean = function()
            return {
                BackgroundTransparency = Thread:Animation(1,Transition)
            }
        end,
        Thread:Create "Frame" {
            AnchorPoint = Vector2.new(.5,.5);
            Position = UDim2.fromScale(.5,.5);
            Size = UDim2.new(1,-7,1,-7);
            BackgroundTransparency = 1;
            Thread:Create "UIStroke" {
                Thickness = 2;
                Transparency = Thread:Animation(StrokeTransprency,Transition);
                Color = Thread:Animation(StrokeColor,Transition)
            },
            Thread:Create "UICorner" {
                CornerRadius = CornerRadius;
            },
        },
        Thread:Create "TextLabel" {
            Size = UDim2.fromScale(1,.8);
            TextSize = 25 * .9;
            ZIndex = 2;
            Text = "Clear chat command logs";
            TextXAlignment = Enum.TextXAlignment.Center;
            TextYAlignment = Enum.TextYAlignment.Center;
            FontFace = EquippedFont;
            BackgroundTransparency = 1;
            AnchorPoint = Vector2.new(.5,.5);
            TextColor3 = Thread:Animation(FgColor,Transition);
            Position = UDim2.fromScale(.5,.45);
            TextTransparency = Thread:Animation(0,Transition, {From = 1});
            OnClean = function()
                return {
                    TextTransparency = Thread:Animation(1,Transition)
                }
            end,
            function (Entity)
                local ParentSize: UDim2 = Entity.Parent.Size
                Entity.Parent.Size = UDim2.new(0,Entity.TextBounds.X + 25,ParentSize.Y.Scale,ParentSize.Y.Offset)
            end
        },
        
    }
    return function ()
        if Thread.IsActive then
            Thread:Destroy()
        
        end
    end
end
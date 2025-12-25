local Types = require(script.Parent.Parent.Parent.Packages._Index["mountaindouw_faye@2.0.6"].faye.FayeTypes);
local Faye = require(script.Parent.Parent.Parent.Packages.faye);
local OCiTypes = require(script.Parent.Parent.Parent.ClientUtilities.OCITypes)
local EquippedFont = Font.new("rbxasset://fonts/families/SourceSansPro.json",Enum.FontWeight.SemiBold,Enum.FontStyle.Normal);
local Transition = Faye.Info(.2);

return function (ImportedFaye: Types.Thread, Target: Frame, Content: OCiTypes.msgType)
    local Thread = ImportedFaye:Extend()
    local ImgColor = Thread:Value(Color3.new(1,1,1));
    local BgTransparency = Thread:Value(1)
    local In = false
    local function updIn()
        if In == true then
            BgTransparency:Set(0);
            ImgColor:Set(Color3.new())
        else
            BgTransparency:Reset()
            ImgColor:Reset()
        end
    end
    Thread:Create "Frame" {
        Size = UDim2.new(.45,0,0,20);
        Parent = Target;
        Thread:Create "UICorner" {
            CornerRadius = UDim.new(1);
        },

        OnClean = function()
            return {
                BackgroundTransparency = Thread:Animation(1,Transition)
            }
        end,
        BackgroundColor3 = Color3.new(.1,.1,.1);
        BackgroundTransparency = Thread:Animation(.25,Transition,{From = 1});
        Thread:Create("TextButton") {
            Thread:Create "UICorner" {
                CornerRadius = UDim.new(1);
            },
            ZIndex = 2;
            Size = UDim2.fromOffset(30,20);
            AnchorPoint = Vector2.new(1,0);
            Position = UDim2.fromScale(1,0);
            AutoButtonColor = false;
            BackgroundTransparency = Thread:Animation(BgTransparency,Transition);
            MouseButton1Click = function()
                Thread:Destroy()
            end;
            MouseEnter = function()
                In = true;
                updIn()
            end,
            MouseLeave = function()
                In = false
                updIn()
            end,
            OnClean = function()
                return {
                    BackgroundTransparency = Thread:Animation(1,Transition)
                }
            end,
            Thread:Create "ImageLabel" {
                Size = UDim2.fromScale(.85,.85);
                AnchorPoint = Vector2.new(.5,.5);
                Position = UDim2.fromScale(.5,.5);
                ImageColor3 = Thread:Animation(ImgColor,Transition),
                BackgroundTransparency = 1;
                ImageTransparency = Thread:Animation(0,Transition,{From = 1}),
                Image = "rbxassetid://85829244417709",
                Instance.new("UIAspectRatioConstraint"),
                OnClean = function()
                    return {
                        ImageTransparency = Thread:Animation(1,Transition)
                    }
                end,
            }
        };
        Thread:Create "TextBox" {
            Size = UDim2.fromScale(1,.8);
            TextSize = 20 * .9;
            Text = Content;
            TextXAlignment = Enum.TextXAlignment.Left;
            FontFace = EquippedFont;
            BackgroundTransparency = 1;
            TextColor3 = Color3.new(1,1,1);
            AnchorPoint = Vector2.new(0,.5);
            Position = UDim2.new(0,3,.5,0);
            ClearTextOnFocus = false;
            TextEditable = false;
            TextTransparency = Thread:Animation(0,Transition,{From = 1}),
            OnClean = function()
                return {
                    TextTransparency = Thread:Animation(1,Transition)
                }
            end,
            function (Entity)
                local ParentSize: UDim2 = Entity.Parent.Size
                Entity.Parent.Size = UDim2.new(0,Entity.TextBounds.X + 30 + 6,ParentSize.Y.Scale,ParentSize.Y.Offset)
            end
        }
    }
end
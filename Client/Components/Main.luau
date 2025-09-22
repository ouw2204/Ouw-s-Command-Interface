
local Faye = require(script.Parent.Parent.Packages.faye);
local InInfo = Faye.SpringInfo(.3,1,.5);
local OutInfo = Faye.Info(.2)

return function (Target: Instance,Player: Player, CleranceLevel: number, Data: any)
    local Thread = Faye.new();
   
    local Box: TextBox = Thread:Create "TextBox" {
        Size = UDim2.fromScale(1,.8);
        AnchorPoint = Vector2.new(.5,.5);
        Position = UDim2.fromScale(.5,.5);
        TextScaled = true;
        FontFace = Font.fromEnum(Enum.Font.SourceSansSemibold);
        [Thread:MethodSignaled("GetPropertyChangedSignal","Text")] = function(Entity: Instance,New: string)
            print(New," is new")
        end
    };
    local BoxHolder = Thread:Create "Frame" {
        Size = UDim2.new(1,0,1,0);
        BackgroundTransparency = .2;
        Box;
    }
    local BoxInstance = BoxHolder.Instance;
    
    Thread:Create "Frame" {
        Parent = Target;
        Size = Thread:Animation(UDim2.new(1,0,0,25),InInfo,{From = UDim2.new(1,0,0,9)});
        AnchorPoint = Vector2.new(.5,.5);
        Position = UDim2.fromScale(.5,.5);
        BackgroundColor3 = Color3.fromRGB(.2,.2,.2);
        BackgroundTransparency = .4;
        Thread:Create "UIListLayout" {
            HorizontalAlignment = Enum.HorizontalAlignment.Center;
            VerticalAlignment = Enum.VerticalAlignment.Center;
            FillDirection = Enum.FillDirection.Horizontal;
        };
        OnClean = function(Thread, Entity: Instance)
            return {
                BackgroundTransparency = Thread:Animation(1,OutInfo);
            }
        end;
        BoxHolder;
    }
    Box:CaptureFocus()
    return function ()
        Thread:Destroy()
    end
end
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Packages.faye);
local m = {};

function m.First(Thread: Types.Thread,InInfo: (Types.Info | Types.SpringInfo), InInfoLinear: (Types.Info | Types.SpringInfo), OutInfo: (Types.Info | Types.SpringInfo))
    return {
       Thread:Create "Frame" {
            Size = UDim2.fromScale(1,1);
            Thread:Create "UICorner" {
                CornerRadius = UDim.new(1);
            }
        };
        Thread:Create "Frame" {
            Size = UDim2.fromScale(1,.5);
            Position = UDim2.fromScale(0,.5);
        }
    }
end
function m.Both(Thread: Types.Thread,InInfo: (Types.Info | Types.SpringInfo), InInfoLinear: (Types.Info | Types.SpringInfo), OutInfo: (Types.Info | Types.SpringInfo))
    return {
        Thread:Create "Frame" {
            Size = UDim2.fromScale(1,1);
            Thread:Create "UICorner" {
                CornerRadius = UDim.new(1);
            }
        };
    }
end
function m.Center(Thread: Types.Thread,InInfo: (Types.Info | Types.SpringInfo), InInfoLinear: (Types.Info | Types.SpringInfo), OutInfo: (Types.Info | Types.SpringInfo))
    return {
        Thread:Create "Frame" {
            Size = UDim2.fromScale(1,1);
        }
    }
end
function m.Last(Thread: Types.Thread,InInfo: (Types.Info | Types.SpringInfo), InInfoLinear: (Types.Info | Types.SpringInfo), OutInfo: (Types.Info | Types.SpringInfo))
    return {
        Thread:Create "Frame" {
            Size = UDim2.fromScale(1,1);
            Thread:Create "UICorner" {
                CornerRadius = UDim.new(1);
            }
        };
        Thread:Create "Frame" {
            Size = UDim2.fromScale(1,.5);
        }
    }
end
return m;
local Workspace = game:GetService("Workspace")
local Enums = require(script.Parent.Parent.Utilities.OCIEnums)

return {
	Clearance = 1;
	Keys = {
		[1] = {
			Type = Enums.Players;
            Required = true;
		};
        [2] = {
			Type = Enums.Player;
			Name = "To";
            Required = false;
		};
	};
    Server = function(Caster: Player, From: {Player}, To: Player)
        if  To ~= nil and To.Character ~= nil and To.Character.PrimaryPart ~= nil then
			local ToPosition = To.Character.PrimaryPart.Position
			for i,v in pairs(From) do
				if v.Character ~= nil and v.Character.PrimaryPart ~= nil then
					v.Character:MoveTo(ToPosition)
				end				
			end
		else
			error(`{To}, is invalid or just died`)
		end
    end,
    
}
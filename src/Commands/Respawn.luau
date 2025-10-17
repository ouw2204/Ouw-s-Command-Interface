local Workspace = game:GetService("Workspace")
local Enums = require(script.Parent.Parent.Utilities.OCIEnums)

return {
	Clearance = 1;
	Keys = {
		[1] = {
			Type = Enums.Players;
            Required = true;
		};
        
	};
    
    Server = function(Caster: Player, Players: {Player})
        for _,v in ipairs(Players) do
			v:LoadCharacter()
		end
    end
}
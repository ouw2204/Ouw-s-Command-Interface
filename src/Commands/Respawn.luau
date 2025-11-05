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
			Type = Enums.Boolean;
            Required = false;
		};
	};
    
    Server = function(Caster: Player, Players: {Player}, InPlace: boolean)
        for _,v in ipairs(Players) do
			if v.Character ~= nil and v.Character.PrimaryPart ~= nil then
				local CF = v.Character.PrimaryPart.CFrame;
				v:LoadCharacter()
				if InPlace then
					v.Character:PivotTo(CF);
				end
			end
		end
    end
}
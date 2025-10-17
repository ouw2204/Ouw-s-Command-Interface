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
			Type = Enums.String,
		}
	};
    
    Server = function(Caster: Player, Players: {Player}, Reason: string?)
		Reason = Reason or "no given reason "
        for _,v in ipairs(Players) do
			v:Kick(`Kicked by {Caster.Name} for {Reason}`)
		end
    end
}
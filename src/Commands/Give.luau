local Enums = require(script.Parent.Parent.Utilities.Enums)

return {
	Clearance = 5;
	Keys = {
		[1] = {
			Type = Enums.Player;
            Required = true;
		};
        [2] = {
			Type = Enums.String;
            Required = true;
		}
	};
    Server = function()
        
    end,
    Client = function()
        
    end
}
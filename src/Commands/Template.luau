type Command = {
	Clearance: number;
	Priority: number?;
	Keys: {
		[number]: {
			Type: any;
			Name: string?;
			Required: boolean?;
			Suggester: ((CommandString: {[number]: string}, Commands: {[number]: Command?}) -> ({[number]: string}?, boolean?, {[string]: number}?) ) | {number: string | {Name: string?, Image: string?, Text: string?, CornerRadius: UDim?}} ?;
			Completer: ((CurrentText: string,CommandString: {[number]: string} ) -> any)?;
			BgColor: Color3?;
			FgColor: Color3?;
		}
	};
	Server: (Caster: Player, ...any) -> ()?;
	Client: (Thread: any, Target: Frame | ScrollingFrame?, ...any ) -> ()?;
}
--|| DON'T EDIT ANYTHING ABOVE ||--

--look in the core code for some default types(OCITypes), if the code doesn't use a suggester, or a completer it uses the types to fetch it from the core suggesters and completers.
return {
	Clearance = 999;
	Priority = 0; -- optional: higher values show up earlier in command suggestions (default 0)
	Keys = {
		[1] = {
			Type = "Player";
			Required = false;
		},
		[2] = {
			Type = "Subject";
			Required = true;
			Suggester = {"Option 1", "Option 2"}
		};
		[3] = {
			Type = "Boolean";
			Required = true;
		};
	};
    Client = function(Thread: 'Faye thread type here', ContentFrame: Frame, ...)
        
    end,
    
}:: Command
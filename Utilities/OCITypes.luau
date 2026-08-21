export type Command = {
    Clearance: number;
    Priority: number?;
    Keys: {
        [number]: {
            Type: any;
            Name: string?;
            Required: boolean?;
            Suggester: ((CommandString: {[number]: string}, Commands: {[number]: Command?}) -> ({[number]: string}?, boolean?, {[string]: number}?) ) | {string} ?;
            Completer: ((CurrentText: string,CommandString: {[number]: string} ) -> any)?;
            BgColor: Color3?;
            FgColor: Color3?;
        }
    };
    Server: (Caster: Player, ...any) -> ()?;
    Client: (Thread: any, Target: Frame | ScrollingFrame?, ...any ) -> ()?;
}
export type CompressedCommand = {
    Name: string;
    Content: Command
}
export type msgType = {
    Content: string;
    ContentColor: Color3;
    BgColor: Color3;
}
return nil;
local RunService = game:GetService("RunService")
export type CommandStringType = {[number]: string}
export type CommandType = {[number]: Command?};
export type Command = {
    Clearance: number;
    Keys: {
        [number]: {
            Type: any;
            Name: string?;
            Required: boolean?;
            Suggester: ((CurrentText: string,Commands: CommandType) -> {[number]: string}?)?;
            Completer: ((CurrentText: string,CommandString: CommandStringType ) -> any)?;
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
export type PermissionType = {
    Default: number?;
    Group: {
        Id: number?,
        UseGroupRanks: boolean?,
        Ranks: {
            number: number?
        }?,
    }?,
    Ids: {
        number: number?
    }?,
    Names: {
        string: number?
    }?;
    PlaceIds: {
        number: (PermissionType | number) ?
    }?
}?
--| DON'T TOUCH ANYTHING ABOVE UNLESS YOU KNOW WHAT YOU'RE DOING |--

return {

    Toggle = {
        Keycode = Enum.KeyCode.Semicolon,
        KeycodeReps = 2,
    },
    Prefix = ":";
    Clearances = {
        Default = 5;
    }
}:: {
    Toggle: {
        Keycode: Enum.KeyCode?,
        KeycodeReps: number?,
    },
    Prefix: string?;
    Clearances: PermissionType;
}
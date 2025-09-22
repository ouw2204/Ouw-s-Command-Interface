return {

    Toggle = {
        Keycode = Enum.KeyCode.Semicolon,
        KeycodeReps = 2,
    },

    --| DON'T TOUCH ANYTHING BELOW UNLESS YOU KNOW WHAT YOU'RE DOING |--
}:: {
    Toggle: {
        Keycode: Enum.KeyCode?,
        KeycodeReps: number?,
    },
    Permissions: {
        Group: {
            Id: number?,
            Ranks: {
                number: number?
            }?,
        }?,
        Ids: {
            number: number?
        }?,
        Names: {
            string: number?
        }?
    }?
}
# OCI - Ouw's Command Interface

OCI is an admin command system for Roblox. It gives players with enough clearance a command bar with live suggestions, and lets them run the same commands from chat with a prefix. Commands are plain ModuleScripts, so adding your own is a matter of dropping a module into a folder.

- **Command bar** — opens with a key combo, suggests commands and arguments as you type, and shows required and optional arguments differently.
- **Chat commands** — `:kick SomePlayer "being rude"` runs the same command from chat.
- **Clearance levels** — permissions by user id, username, group rank or place, checked on the server.
- **Custom commands** — with typed arguments, custom suggestions, and code that runs on the server, the client, or both.
- **Audit hook** — a server event that fires for every command attempt, allowed or not.

## Installation

### From the model file

1. Download `OCI.rbxm` from the [releases page](https://github.com/ouw2204/Ouw-s-Command-Interface/releases) (it is also in the root of this repository) and insert it into **ServerScriptService**.
2. Move `OCI > Client > Packages` into **ReplicatedStorage**, so it sits at `ReplicatedStorage.Packages`. OCI loads its UI libraries ([faye](https://wally.run/package/mountaindouw/faye) and textplus) from that path.
3. Set up your clearances (see [Configuration](#configuration)). **Do this before publishing**: out of the box every player has clearance 5, which is enough to run every built-in command, including `Kick`.

### With Rojo

Tools are pinned in `rokit.toml` (Rojo 7.5.1, Wally 0.3.2).

```bash
rokit install
wally install
rojo serve                                   # sync into an open place
rojo build -o "Ouw-s-Command-Interface.rbxlx" # or build a place file
rojo build pack.project.json -o OCI.rbxm      # rebuild the model
```

`default.project.json` places OCI in ServerScriptService and the packages in `ReplicatedStorage.Packages` for you.

## Using OCI

A player only gets the interface if their clearance is above 0, and only sees the commands their clearance allows.

### Command bar

Press the toggle key twice in a row (`;` `;` by default) to open the bar, and the same again to close it.

Each word gets its own box: the first is the command, the rest are its arguments. Suggestions for the box you are in appear underneath.

| Key | Action |
| --- | --- |
| `Up` / `Down` | Move through the suggestions |
| `Tab` | Accept the suggestion and move to the next argument. On the last argument, runs the command |
| `Enter` | Accept the suggestion and run the command |
| `Backspace` on an empty box | Remove that box and go back to the previous one |
| `Shift` + `Tab` | Release the bar so you can move your character, or take focus back |

Pasting text with spaces in it fills several boxes at once.

### Chat

Type the prefix (`:` by default) followed by the command and its arguments:

```
:respawn me true
:bring all SomePlayer
:kick SomePlayer "being rude"
```

Command names are not case-sensitive. Wrap an argument in quotes if it contains spaces. Results appear at the top of the screen, with a button to clear them.

### Built-in commands

| Command | Arguments | What it does |
| --- | --- | --- |
| `Bring` | players, destination player | Moves the players to the destination player |
| `Kick` | players, reason (optional) | Kicks the players |
| `Respawn` | players, in place (`true` / `false`) | Respawns the players, in the same spot if in place is `true` |

Player arguments accept a username or `Me`. Arguments that take several players also accept `All` and `All Except Me`.

## Configuration

Create a folder named `OCIFolder` in **ReplicatedStorage** and add a ModuleScript named `Configuration` that returns a table. Each top-level key you return replaces the default for that key.

```lua
return {
    Toggle = {
        Keycode = Enum.KeyCode.Semicolon, -- key that opens the bar
        KeycodeReps = 2,                  -- how many quick presses it takes
    },
    Prefix = ":",                         -- chat prefix; false turns chat commands off
    Clearances = {
        Default = 0,                      -- everyone else
        Ids = { [123456789] = 5 },        -- by UserId
        Names = { SomePlayer = 3 },       -- by username
        Group = {
            Id = 1234567,
            Ranks = { [255] = 5, [100] = 2 }, -- group rank -> clearance
            UseGroupRanks = false,            -- true: use the rank number itself as clearance
        },
        PlaceIds = { [987654321] = 1 },   -- per place: a number, or another table like this one
    },
}
```

To turn the command bar off and keep chat commands, return `Toggle = {}`.

**How clearance is worked out:** a player starts at `Default`. An entry in `Ids` replaces that. `Group`, `Names` and `PlaceIds` can then only raise it. The result is cached until the player leaves, so changes to group rank apply the next time they join.

A command runs if the player's clearance is at least the command's `Clearance`. The check happens on the server.

## Writing commands

Add a folder named `Commands` to `ReplicatedStorage.OCIFolder` and put one ModuleScript per command in it. The module's name is the command's name. Put only ModuleScripts in that folder, and give each a name that no built-in command uses.

```lua
return {
    Clearance = 2,  -- minimum clearance needed
    Priority = 0,   -- optional: higher shows earlier in the command suggestions
    Keys = {        -- the arguments, in order
        [1] = { Type = "Players", Required = true },
        [2] = { Type = "Number", Name = "Amount", Required = true },
    },
    Server = function(Caster: Player, Targets: { Player }, Amount: string)
        for _, Target in Targets do
            Target.leaderstats.Coins.Value += tonumber(Amount)
        end
    end,
}
```

A command needs `Server`, `Client`, or both. `src/Commands/Template.luau` has the full type.

Command modules are loaded on both the server and the client, so the source is visible to players. Keep secrets out of them.

### Arguments

Each entry in `Keys` describes one argument.

| Field | Meaning |
| --- | --- |
| `Type` | `"Player"`, `"Players"`, `"Boolean"`, `"String"`, `"Number"`, or any name of your own |
| `Name` | Label used in error messages (defaults to the type) |
| `Required` | `true` if the command cannot run without it |
| `Suggester` | What to suggest for this argument |
| `Completer` | Turns the typed text into the value your functions receive |

What your functions receive for each built-in type:

| Type | Suggestions | Value received |
| --- | --- | --- |
| `Player` | `Me` and everyone in the server | a `Player` |
| `Players` | `Me`, `All`, `All Except Me` and everyone in the server | a list of `Player`s |
| `Boolean` | `true`, `false` | a boolean |
| `String`, `Number`, your own | none | the text as typed (use `tonumber` for numbers) |

**`Suggester`** is either a list or a function. A list can hold strings, or tables with `Name`, `Text`, `Image` and `CornerRadius` to show an image next to the entry:

```lua
Suggester = { "Sword", "Shield" }
```

A function receives what has been typed so far and the available commands, and returns the list:

```lua
Suggester = function(CommandString, Commands)
    local Names = {}
    for _, Team in game:GetService("Teams"):GetTeams() do
        table.insert(Names, Team.Name)
    end
    return Names
end
```

It can also return `true` as a second value to have the list sorted, and a table of `name -> priority` as a third.

**`Completer`** receives the text typed for the argument and all the argument texts, and returns the value to pass on. Return `nil` for text that isn't valid; on a required argument that stops the command with an error message. It runs on the client, so the value must be something that can be sent to the server.

```lua
Completer = function(CurrentText, CommandString)
    return game:GetService("Teams"):FindFirstChild(CurrentText)
end
```

### Server and Client functions

```lua
Server = function(Caster: Player, ...) end
Client = function(Thread, ContentFrame, ...) end
```

After the fixed parameters, both receive the arguments in the order of `Keys`. If a command has both, `Client` runs first.

- `Server` runs on the server after the clearance check. `Caster` is the player who ran the command.
- `Client` runs on the caster's machine. `Thread` is a faye thread and `ContentFrame` is the frame where results are shown, for building your own UI.

If either function errors, the error is shown to the caster in red. `Server` can also return a message to show:

```lua
return {
    Content = "Gave 50 coins",
    ContentColor = Color3.new(1, 1, 1),
    BgColor = Color3.fromRGB(40, 120, 60),
}
```

## Logging command use

The server fires a BindableEvent for every attempt to run a command, including attempts refused for lack of clearance:

```lua
local CommandRan = game.ReplicatedStorage:WaitForChild("OCIServerHolder"):WaitForChild("CommandRan")

CommandRan.Event:Connect(function(Player: Player, Command: string, Allowed: boolean, ...)
    print(Player.Name, "ran", Command, Allowed and "(allowed)" or "(refused)", ...)
end)
```

## Project layout

| Path | Contents |
| --- | --- |
| `src/Server.server.luau` | Clearances, command loading, remotes |
| `src/Commands/` | Built-in commands and the command template |
| `Client/` | Command bar UI and command execution |
| `ClientUtilities/` | Suggestion and completion helpers |
| `Utilities/` | Default configuration, types and enums |
| `Packages/` | Wally dependencies |

## License

OCI is released under the [MIT License](LICENSE).

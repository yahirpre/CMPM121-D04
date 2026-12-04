# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

An eel that eats "fish", lives in the ocean, it will be fast paced and intense.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
| Levels In Text Files | Language | Done when levels can be loaded properly and are playable |
| Sound As Code | Content | Done when the game audio feels satisfying to play (or at least 3) |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| Eel | the player character | `dragon.glb` and `dragon.gd` |
| Fish | Food that player eats to earn points and increase speed | `build_art.py`, `fish.gd` |
| Levels | Various areas for the player to play in | `core/levels` |

## Where things live

Rules live in `core/`, events such as crashing or eating are handled within `session.gd`, drawing will stay in `main.gd` as it was before. Our level designs are stored inside of a sub folder of `core/` called `Levels/` and our sounds live outside of the `core/` folder in their own `sounds/` folder.

## Adding a tile kind

New tile idea: fish tiles that hold food for the player.

General process:
1. Add a file for its class in core folder,
2. Use `build_art.py` to create its visual and its build function
3. Add to `board.gd` so it can actually be added to the stage data
4. Include any tick calls in `main.gd`

## Patterns, and what they bought us

| Pattern | Location | Explanation |
| --- | --- | --- |
| Data-Driven Content | `core/Levels/` | The Level*.txt file parsing keeps us from having to hard code every level with verbose blocks of code and makes validating these levels with tests much easier. |
| Command Queue | `core/dragon.gd` | `dragon._turns` functions like a command queue, holding each turn until the next tick can execute it. It helps handle quick player input |
| Flyweight | `app/main.gd` | `meshes` is a Dictionary that holds the necessary keys and corresponding kit pieces for items. Drawing an object calls `meshes` instead of each instance holding the reference which saves memory. |
| Single Responsibility Principle | `app/sound.gd` | The Sound class handles the creation of AudioStreamPlayer objects and preloading of audio assets. No other file deals with sound unless using the global `sound_bus` object to play a sound such as `play_crash  |
| Open/Closed Principle | `core/Levels/` | A new level requires creating a new file without editing any existing file. Editing a level requires little understanding of other scripts |


## One idea we carried over

_Pick one idea you used earlier this quarter in TypeScript (for example a Command queue,
a core kept apart from the framework, data-driven content, or a boundary gate) and
describe its transfer at three levels:_

### Data-Driven Content

- **The problem:** Hard-coding levels as an array is less intuitive and make validating and testing them much more difficult.
- **The practice:** Use text files and characters to represent tiles in a level such as `# -> Wall`. The level then gets converted into an array and that array gets built onto the board in `board.gd`
- **The mechanism:** In GDScript, we have to create functions that verify that all characters in a level correlate to a specific tile like a wall or the eel. In Typescript, we could create `type Tile = "#" | "e" | " "` that can catch invalid tiles in a compile error.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| Playing audio | [AudioStreamPlayer Documentation](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html) | Helped us understand how Godot plays audio feedback non-positionally for game events like losing/winning a level and eating a fish
<!-- | _what the tool does_ | _manual page or source file_ | _what we ran or looked at_ | -->

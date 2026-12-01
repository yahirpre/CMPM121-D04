## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

const LEVEL_FILE_EXTENSION = ".txt"

var board: Board
var dragon: Dragon
var fish: Vector2i
var next_fish: int = 0
var grid: Vector2i
var rng_seed: int = 121
var rng := RandomNumberGenerator.new()

# result: -1 is loss, result: 1 is win, result: 0 is in-play
var state: Dictionary = {"score": 0, "result": 0, "level": ""}
var game_started: bool = false


func _init(level_path: String) -> void:
	print("Session received path: ", level_path)

	var level_data = Board.convert_file_to_array(level_path)

	print("Loaded level lines: ", level_data.size())

	board = Board.build_from_text_array(Board.convert_file_to_array(level_path))
	state["level"] = level_path.get_file().trim_suffix(LEVEL_FILE_EXTENSION)

	var grid_size: Vector2i = board.size
	dragon = Dragon.new(board.player_spawn, grid_size)
	grid = grid_size
	rng.seed = rng_seed
	spawn_fish_next()


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> bool:
	if state.result == 0 and game_started:
		dragon.tick()
		check_crash(dragon.body[0])
		check_eat(dragon.body[0])

	return not state.result


func check_crash(cell: Vector2i):
	if board.is_solid(cell) == true or is_dragon_body(cell) == true:
		Sound.sound_bus.play_crash()
		lose()


func is_dragon_body(cell: Vector2i) -> bool:
	#start at index 1 to skip head
	for i in range(1, dragon.body.size()):
		if dragon.body[i] == cell:
			return true

	return false


func lose():
	print("Lose")
	state.result = -1


func win():
	print("Win")
	state.result = 1


func is_fish(position: Vector2i):
	return fish == position


func check_eat(cell: Vector2i):
	if is_fish(cell):
		print("eat")
		Sound.sound_bus.play_eat()
		dragon.grow()
		state.score += 1

		# change fish position
		# spawn_fish_random(grid)
		spawn_fish_next()


func spawn_fish_random(grid_size):
	fish = Vector2i(rng.randi_range(2, grid_size.x - 2), rng.randi_range(2, grid_size.y - 2))


func spawn_fish_at(point: Vector2i):
	if board.is_solid(point) == false:
		print("Spawning fish at ", point)
		fish = point


func spawn_fish_next():
	if next_fish < board.food_spawns.size():
		print("Spawning fish #", next_fish)
		spawn_fish_at(board.food_spawns[next_fish])
		next_fish += 1
	else:
		print("All marked fish were eaten. Spawning randomly")
		spawn_fish_random(board.size)

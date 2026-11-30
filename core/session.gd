## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

var board: Board
var dragon: Dragon
var fish: Vector2i
var next_fish: int = 0
var grid: Vector2i
var rng_seed: int = 121
var rng := RandomNumberGenerator.new()

# result: -1 is loss, result: 1 is win, result: 0 is in-play
var state: Dictionary = {"score": 0, "result": 0}


func _init(grid_size: Vector2i) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	grid = grid_size
	rng.seed = rng_seed
	spawn_fish_random(grid)


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> bool:
	if state.result == 0:
		dragon.tick()
		check_crash(dragon.body[0])
		check_eat(dragon.body[0])

	return not state.result


func check_crash(cell: Vector2i):
	if board.is_solid(cell) == true:
		lose()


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
		dragon.grow()
		state.score += 1

		# change fish position
		spawn_fish_random(grid)


func spawn_fish_random(grid_size):
	fish = Vector2i(rng.randi_range(2, grid_size.x - 2), rng.randi_range(2, grid_size.y - 2))

func spawn_fish_at(point: Vector2i):
	if (board.is_solid(point) == false):
		fish = point

func spawn_next_fish():
	while (next_fish < board.fishSpawns.size()):
		spawn_fish_at(board.fishSpawns[next_fish])
		next_fish += 1
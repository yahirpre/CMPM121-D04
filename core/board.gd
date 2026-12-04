## The ground the dragon moves over: one tile kind per cell (Type Object).
## Rules ask what a kind means, never which kind it is, so a new kind is a new
## row in TILES plus a piece of the same name in tools/build_art.py.
class_name Board
extends RefCounted

const DELIMITERS = ["", " ", "//"]  # Empty  # Also empty  # Comment

## What each tile kind means to the rules.
const TILES := {
	"floor": {"solid": false},
	"wall": {"solid": true},
	"player": {"solid": false},
	"0": {"solid": false},
	"1": {"solid": false},
	"2": {"solid": false},
	"3": {"solid": false},
	"4": {"solid": false},
	"5": {"solid": false},
	"6": {"solid": false},
	"7": {"solid": false},
	"8": {"solid": false},
	"9": {"solid": false},
}

var size: Vector2i
var tiles := {}  # Vector2i cell -> tile kind name
var player_spawn: Vector2i = Vector2i.ZERO
var food_spawns: Array[Vector2i] = [
	Vector2i.ZERO,
	Vector2i.ZERO,
	Vector2i.ZERO,
	Vector2i.ZERO,
	Vector2i.ZERO,
	Vector2i.ZERO,
	Vector2i.ZERO,
	Vector2i.ZERO,
	Vector2i.ZERO,
	Vector2i.ZERO
]
var infinite_run = false


## A floor ringed by walls: the default until you load levels from text files.
static func bordered(grid_size: Vector2i) -> Board:
	var board := Board.new()
	board.size = grid_size
	for x in grid_size.x:
		for y in grid_size.y:
			var edge := x == 0 or y == 0 or x == grid_size.x - 1 or y == grid_size.y - 1
			board.tiles[Vector2i(x, y)] = "wall" if edge else "floor"
	return board


func kind_at(cell: Vector2i) -> String:
	return tiles.get(cell, "wall")  # off the board counts as wall


func is_solid(cell: Vector2i) -> bool:
	return TILES[kind_at(cell)].solid


static func convert_file_to_array(file_path: String) -> Array[String]:
	if FileAccess.file_exists(file_path) == false:
		printerr('"' + file_path + "\" doesn't exist!")

	var raw_level = FileAccess.open(file_path, FileAccess.READ)
	if raw_level == null:
		printerr('"' + file_path + "\" couldn't be opened for some reason!")

	var cooked_level: Array[String] = []

	while raw_level.get_position() < raw_level.get_length():
		var line: String = raw_level.get_line()
		# print("Line is \"", line, "\"")
		var skip = false
		for delimiter in DELIMITERS:
			if line.length() >= delimiter.length():
				for i in delimiter.length():
					if line[i] == delimiter[i]:
						skip = true
			else:
				skip = true

		if skip == false:
			cooked_level.append(line)

	return cooked_level


# Theoretically it will parse the file as an array of characters with each new line
# as a new item in the array. So we can create each layer in the Y by following each
# literal layer in the array and create each layer in the X by following the
# character's placement within the string
static func build_from_text_array(level: Array[String], strict_validate: bool = false) -> Board:
	var board: Board = Board.new()

	board.size = Vector2i(level[0].length(), level.size())
	for x in board.size.x:
		for y in board.size.y:
			var point = Vector2i(x, y)
			var tile = get_tile(level[y][x])

			if board.is_edge(point, board.size):
				tile = "wall"

			if tile == "player":
				board.player_spawn = point
				tile = "floor"

			if tile.is_valid_int():
				var spawn_num: int = tile.to_int()
				if board.food_spawns[spawn_num] != Vector2i.ZERO:
					printerr(
						point,
						" is food #",
						spawn_num,
						", but that one already exists at ",
						board.food_spawns[spawn_num]
					)
				# Theoretically, this shouldn't be possible, but just to be safe...
				elif spawn_num > board.food_spawns.size():
					printerr(point, " is not a valid food spawn number!")
				else:
					board.food_spawns[spawn_num] = point
					tile = "floor"

			board.tiles[point] = tile

	# Clean the food spawns of placeholders
	while board.food_spawns.has(Vector2i.ZERO):
		board.food_spawns.erase(Vector2i.ZERO)

	if strict_validate == true:
		if validate_board(board) == true:
			return board

		return null

	validate_board(board)
	return board


static func validate_board(board: Board) -> bool:
	var result: bool = true

	# Validate border
	for point in board.tiles.keys():
		if board.is_edge(point, board.size) and board.tiles[point] != "wall":
			printerr("Board validation issue: ", point, " is a gap in the level edge!")
			result = false

	# Validate player spawn
	if board.player_spawn == Vector2i.ZERO:
		printerr("Board validation issue: ", "Level has no spawn point!")
		result = false

	# validate food spawns
	if board.food_spawns.size() == 0:
		printerr("Board validation issue: ", "Board has no food!")
		result = false
	elif board.food_spawns.size() > 10:
		printerr("Board validation issue: ", "Board has too much food! ", board.food_spawns.size)
		result = false

	for i in range(0, board.food_spawns.size()):
		var point: Vector2i = board.food_spawns[i]
		if board.is_edge(point, board.size) || board.is_solid(point):
			printerr("Board validation issue: ", "Food ", i, " is spawns inside a wall! ", point)
			result = false

	return result


static func get_tile(tile: String) -> String:
	match tile:
		"#":
			return "wall"
		" ":
			return "floor"
		"e":
			return "player"

	# For food spawns | limited to ten spawn points (0-9)
	if tile.is_valid_int() && (tile.to_int() >= 0 && tile.to_int() <= 9):
		return tile

	printerr(tile, " is not a valid tile type!")
	return "error"


func is_edge(point: Vector2i, grid_size: Vector2i) -> bool:
	return (
		(point.x == 0)
		or (point.y == 0)
		or (point.x == grid_size.x - 1)
		or (point.y == grid_size.y - 1)
	)

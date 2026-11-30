## The ground the dragon moves over: one tile kind per cell (Type Object).
## Rules ask what a kind means, never which kind it is, so a new kind is a new
## row in TILES plus a piece of the same name in tools/build_art.py.
class_name Board
extends RefCounted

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
var playerSpawn: Vector2i = Vector2i.ZERO
var foodSpawns: Array[Vector2i]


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

static func build_from_text_file(filePath: String) -> Board:
	return(build_from_text_array(convert_file_to_array(filePath)))

static func convert_file_to_array(filePath: String) -> Array[String]:
	if (FileAccess.file_exists(filePath) == false):
		printerr("\"" + filePath + "\" doesn't exist!")
	
	var raw_level = FileAccess.open(filePath, FileAccess.READ)
	if (raw_level == null):
		printerr("\"" + filePath + "\" couldn't be opened for some reason!")

	var cooked_level: Array[String] = []

	while raw_level.get_position() < raw_level.get_length():
		cooked_level.append(raw_level.get_line())

	return(cooked_level)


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

			if (is_edge(point, board.size)): tile = "wall"

			board.tiles[point] = tile
			if (tile == "player"):
				board.playerSpawn = point

	if (strict_validate == true):
		if (validate_board(board) == true): 
			return(board)
		else:
			return(null)
	else:
		validate_board(board)
		return(board)

static func validate_board(board: Board) -> bool:
	var result:bool = true

	# Validate border
	for point in board.tiles.keys():
		if (is_edge(point, board.size) and board.tiles[point] != "wall"):
			printerr(point, " is a gap in the level edge!")
			result = false

	# Validate player spawn
	if (board.playerSpawn == Vector2i.ZERO):
		printerr("Level has no spawn point!")
		result = false

	# validate food spawns
	if (board.foodSpawns.size() == 0):
		printerr("Board has no food!")
		result = false
	elif (board.foodSpawns.size() > 10):
		printerr("Board has too much food! ", board.foodSpawns.size)
		result = false

	for i in range(0,board.foodSpawns.size):
		var point: Vector2i = board.foodSpawns[i]
		if (is_edge(point, board.size) || is_solid(point)):
			printerr("Food ", i, " is spawns inside a wall! ", point)
			result = false
	
	return(result)

static func get_tile(tile: String) -> String:
	match tile:
		"#":
			return("wall")
		" ":
			return("floor")
		"e":
			return("player")

	# For food spawns | limited to ten spawn points (0-9)
	if (tile.is_valid_int() && (tile.to_int() >= 0 && tile.to_int() <= 9)):
		return(tile)
	
	
	printerr(tile, " is not a valid tile type!")
	return("error")

func is_edge(point: Vector2i, grid_size: Vector2i) -> bool:
	return((point.x == 0) or (point.y == 0) or (point.x == grid_size.x - 1) or (point.y == grid_size.y - 1))
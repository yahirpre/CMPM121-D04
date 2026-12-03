## The dragon's rules on the grid: no Nodes, no engine callbacks, testable headless.
class_name Dragon
extends RefCounted

const MAX_QUEUED_TURNS := 2

var size: Vector2i
var body: Array[Vector2i] = []  # head first
var heading := Vector2i.RIGHT

var _turns: Array[Vector2i] = []  # turns wait here until the next tick (Command)


func _init(start: Vector2i, grid_size: Vector2i, length := 4) -> void:
	size = grid_size

	for i in length:
		body.append(start - heading * i)


## Queue a turn. Ignored if it would reverse into the neck or repeat the last turn,
## so two quick key presses within one tick still behave.
func turn(direction: Vector2i) -> void:
	var last: Vector2i = heading if _turns.is_empty() else _turns.back()
	if direction == last or direction == -last or _turns.size() >= MAX_QUEUED_TURNS:
		return
	_turns.append(direction)


func grow():
	body.append(Kit.back_step(-1, body))


## Advance one cell, taking the next queued turn first. Wrapping around the grid is a
## placeholder: once Session ends the run at solid tiles, the dragon never reaches an edge.
func tick() -> void:
	if not _turns.is_empty():
		heading = _turns.pop_front()
	body.push_front(_wrap(body[0] + heading))
	body.pop_back()


func next_cell() -> Vector2i:
	var next_heading: Vector2i = heading if _turns.is_empty() else _turns.front()
	return _wrap(body[0] + next_heading)


func _wrap(cell: Vector2i) -> Vector2i:
	return Vector2i(posmod(cell.x, size.x), posmod(cell.y, size.y))

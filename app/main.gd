## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(24, 24)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}
const RESTART_KEY := KEY_R
const LEVELS_FOLDER = "res://core/Levels/"
const LEVEL_FILE_PREFIX = "Level"

var level_number: int = 1
var wait_for_next_level: bool = false
var session := Session.new(_parse_level_path())
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var fish := MeshInstance3D.new()
var score_label := Label.new()
var controls_label := Label.new()
var level_complete_message := Label.new()
var stage: Stage

var _clock := 0.0


func _ready() -> void:
	print("Loading level from: ", _parse_level_path())
	print("Level exists: ", FileAccess.file_exists(_parse_level_path()))

	var sound_bus = Sound.new()
	add_child(sound_bus)

	meshes = Stage.load_kit()
	_build_stage()
	_draw_dragon()

	var canvas := CanvasLayer.new()
	add_child(canvas)

	controls_label.position = Vector2(20, 4)
	controls_label.add_theme_font_size_override("font_size", 24)
	canvas.add_child(controls_label)
	controls_label.text = "Controls: Arrow keys to move. R to restart level"

	score_label.position = Vector2(20, 50)
	score_label.add_theme_font_size_override("font_size", 24)
	canvas.add_child(score_label)

	canvas.add_child(level_complete_message)
	level_complete_message.add_theme_font_size_override("font_size", 35)
	level_complete_message.text = "Level complete! Press an arrow key to move on"
	level_complete_message.position = Vector2(
		get_viewport().size.x / 2.0, get_viewport().size.y / 2.0
	)
	# level_complete_message.hide()

	_draw_score()

	add_child(fish)
	_draw_fish()


func _draw_score() -> void:
	score_label.text = "Score: " + str(session.state.score)


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == RESTART_KEY:
			_restart_game()
			return

	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			if session.game_started == false:
				session.game_started = true
				session.dragon.turn(DIRECTIONS[action])
			elif wait_for_next_level == true:
				wait_for_next_level = false
				level_complete_message.hide()
				_next_level()
			else:
				session.dragon.turn(DIRECTIONS[action])


func _process(delta: float) -> void:
	_clock += delta
	while _clock >= TICK_SECONDS:
		_clock -= TICK_SECONDS

		session.tick()
		_draw_dragon()
		_draw_fish()
		_draw_score()

		if session.state.result == 1:
			_win()

	_follow(delta)


func _win():
	wait_for_next_level = true
	level_complete_message.show()


func _restart_game() -> void:
	session = Session.new(_parse_level_path())


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	# remove the previous stage if one exists
	if stage != null:
		stage.queue_free()

	stage = Stage.new(session.board.tiles, meshes)
	add_child(stage)

	# add the camera only if it hasn't already been added
	if camera.get_parent() == null:
		add_child(camera)

	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _draw_fish() -> void:
	fish.mesh = meshes["fish"]
	fish.position = _center(session.fish)


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)


func _get_total_levels() -> int:
	var count := 0
	var files := DirAccess.get_files_at(LEVELS_FOLDER)

	for file_name in files:
		if file_name.begins_with(LEVEL_FILE_PREFIX):
			count += 1

	print(count)
	return count


func _parse_level_path() -> String:
	return LEVELS_FOLDER + LEVEL_FILE_PREFIX + str(level_number) + ".txt"


func _next_level() -> void:
	level_number += 1
	if level_number <= _get_total_levels():
		session = Session.new(_parse_level_path())
		_build_stage()

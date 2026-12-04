extends "res://tests/test_case.gd"

const LEVEL: String = "./core/Levels/DebugLevel.txt"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(LEVEL)
	session.game_started = true
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(LEVEL)
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))

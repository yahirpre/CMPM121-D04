# Sound Manager
class_name Sound
extends Node3D

static var sound_bus: Sound

var crash_player: AudioStreamPlayer
var eat_player: AudioStreamPlayer


func _ready() -> void:

    sound_bus = self
	
    crash_player = AudioStreamPlayer.new()
    eat_player = AudioStreamPlayer.new()

    add_child(crash_player)
    add_child(eat_player)

	# load audio files
    crash_player.stream = preload("res://sounds/game_over.wav")
    eat_player.stream = preload("res://sounds/game_over.wav")


func play_crash() -> void:
    crash_player.play()


func play_eat() -> void:
    eat_player.play()
extends Node2D

signal gameover
signal victory

var score: int = 0
var kills: int = 0
var time_taken: float = 0

## Scoring points
const POINTS_PER_SECOND: int = 10
const WAVE_BASE_POINTS: int = 200
const WAVE_BONUS_POINT_PER_WAVE: int = 50

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	connect("gameover",_on_gameover)
	connect("victory", _on_victory)

## Method for when the player is defeated
func _on_gameover() -> void:
	PlayerInfo.last_level = PlayerInfo.current_level
	PlayerInfo.last_score = score
	PlayerInfo.last_kills = kills
	PlayerInfo.last_time_taken = time_taken
	PlayerInfo.add_high_score(score)
	
	var bgm_tween: Tween = create_tween()
	bgm_tween.tween_property($bgm,"pitch_scale",0.01,2)
	bgm_tween.tween_callback(func(): get_tree().call_deferred("change_scene_to_file","res://menus/death_menu.tscn"))

func _on_victory() -> void:
	PlayerInfo.last_level = PlayerInfo.current_level
	PlayerInfo.last_score = score
	PlayerInfo.last_kills = kills
	PlayerInfo.last_time_taken = time_taken
	PlayerInfo.add_high_score(score)
	PlayerInfo.increment_level()
	
	var bgm_tween: Tween = create_tween()
	bgm_tween.tween_property($bgm,"volume_db",0.01,2)
	bgm_tween.tween_callback(func(): get_tree().call_deferred("change_scene_to_file","res://menus/victory_menu.tscn"))

func get_wave_points(wave_number: int) -> int:
	return WAVE_BASE_POINTS + WAVE_BONUS_POINT_PER_WAVE * wave_number

## Method to add to the total score
func add_score(qty: int) -> void:
	score += qty
	kills += 1
	%ui.emit_signal("score_changed")

func _on_timer_timeout() -> void:
	time_taken += 0.5

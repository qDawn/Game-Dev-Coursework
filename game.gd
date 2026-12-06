extends Node2D

signal gameover

var score: int = 0

## Scoring points
const POINTS_PER_SECOND: int = 10
const WAVE_BASE_POINTS: int = 200
const WAVE_BONUS_POINT_PER_WAVE: int = 50

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	connect("gameover",_on_gameover)
	
func _process(delta: float) -> void:
	print($bgm.volume_db)
	pass
	
	
func _on_gameover() -> void:
	PlayerInfo.last_score = score
	PlayerInfo.add_high_score(score)
	get_tree().call_deferred("change_scene_to_file","res://menus/death_menu.tscn")

func get_wave_points(wave_number: int) -> int:
	return WAVE_BASE_POINTS + WAVE_BONUS_POINT_PER_WAVE * wave_number

func add_score(qty: int) -> void:
	score += qty

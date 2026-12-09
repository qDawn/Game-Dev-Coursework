extends Node2D

signal gameover
signal victory
signal extra_endless_score

var score: int = 0
var kills: int = 0
var possessions: int = 0
var time_taken: float = 0

## Scoring points
const POINTS_PER_SECOND: int = 10
const WAVE_BASE_POINTS: int = 200
const WAVE_BONUS_POINT_PER_WAVE: int = 50

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	connect("gameover",_on_gameover)
	connect("victory", _on_victory)
	connect("extra_endless_score", add_score)

## Method for when the player is defeated
func _on_gameover() -> void:
	clear_screen_projectiles()
	set_player_statistics(false)
	
	var bgm_tween: Tween = create_tween()
	bgm_tween.tween_property($bgm,"pitch_scale",0.01,2)
	bgm_tween.tween_callback(func(): get_tree().call_deferred("change_scene_to_file","res://menus/death_menu.tscn"))

func _on_victory() -> void:
	clear_screen_projectiles()
	set_player_statistics(true)
	PlayerInfo.last_level = PlayerInfo.current_level
	PlayerInfo.increment_level()
	
	var bgm_tween: Tween = create_tween()
	bgm_tween.tween_property($bgm,"volume_db",-50,2)
	bgm_tween.tween_callback(func(): get_tree().call_deferred("change_scene_to_file","res://menus/victory_menu.tscn"))

func set_player_statistics(win: bool) -> void:
	if %Player: 
		score += %Player.current_health*200*PlayerInfo.difficulty
		%ui.emit_signal("score_changed")
	PlayerInfo.last_score = score
	PlayerInfo.last_kills = kills
	PlayerInfo.last_possessions = possessions
	PlayerInfo.last_time_taken = time_taken
	if win:
		PlayerInfo.last_final_score = (score + kills*5 + (max(200-time_taken,0))*10 + possessions*10) * PlayerInfo.difficulty
	else:
		PlayerInfo.last_final_score = (score + kills*5 + possessions*10) * PlayerInfo.difficulty
	PlayerInfo.add_high_score(round(PlayerInfo.last_final_score))

func clear_screen_projectiles() -> void:
	for projectile: Node2D in get_tree().get_nodes_in_group("projectile"):
		projectile.queue_free()
	for spawnable: Node2D in get_tree().get_nodes_in_group("spawnable"):
		spawnable.queue_free()


## Method to add to the total score
func add_score(qty: int) -> void:
	score += qty
	%ui.emit_signal("score_changed")

## Method to increment the kill count
func increment_kills() -> void:
	kills += 1
	
## Method to increment the possession count
func increment_possessions() -> void:
	possessions += 1

func _on_timer_timeout() -> void:
	time_taken += 0.5

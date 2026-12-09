extends Node

var difficulty : float = 1
var highest_level: int = 0
var current_level: int = highest_level
var endless: bool = true
var last_level: int = 0
var last_score: float = 0
var last_kills: int = 0
var last_possessions: int = 0
var last_time_taken: float = 0
var last_final_score: float = 0

var highscores: Array[int] = []
const SAVE_FILE_PATH: String = "user://player_progress.save"

## Function for incrementing the highest level reached by the player.
func increment_level() -> void:
	if current_level == highest_level:
		highest_level += 1
		current_level = highest_level
		save()

## Function for adding a new high score to the array of highscores
func add_high_score(new_score: int) -> void:
	if new_score == 0: return
	highscores.append(new_score)
	highscores.sort()
	highscores.reverse()
	while highscores.size() > 3:highscores.pop_back()
	save()

## Function for loading highscores
func load_save() -> void:
	if not FileAccess.file_exists(SAVE_FILE_PATH): return
	var f = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	var save_info: Dictionary = f.get_var()
	highscores = save_info.get("highscores",[])
	highest_level = save_info.get("progress",0)
	f.close()

## Function for saving highscores
func save() -> void:
	var f = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	var save_info: Dictionary = {"progress": highest_level,
								"highscores": highscores}
	f.store_var(save_info)
	f.close()

func delete_save() -> void:
	if not FileAccess.file_exists(SAVE_FILE_PATH): return
	DirAccess.remove_absolute(SAVE_FILE_PATH)
	difficulty = 1
	highest_level = 0
	current_level = highest_level
	highscores = []

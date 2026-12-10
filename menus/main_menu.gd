extends Control

const OPTION_MENU = preload("uid://dbtsqrdnhsgin")
const CREDIT_MENU = preload("uid://f7wuo864jk2b")

var unlock_all_press_count: int = 0
var last_level: int = 21

func _ready() -> void:
	Options.load_options()
	#load the save
	PlayerInfo.load_save()
	
	#difficulty loading
	%difficulty_button.select(difficulty_to_index(PlayerInfo.difficulty))

	#level loading
	%level_selector.add_item("Tutorial", 0)
	
	for i in range(1, min(PlayerInfo.highest_level+1,last_level+1)):
		%level_selector.add_item("Level %s" % i, i)
	
	# Select the current level
	if !PlayerInfo.current_level:
		PlayerInfo.current_level= %level_selector.item_count-1
	%level_selector.select(PlayerInfo.current_level)
	_on_level_selector_item_selected(PlayerInfo.current_level)
	
	#first play
	if PlayerInfo.highest_level < 1:
		$endless_button.hide()
		$compendium_button.hide()
		%difficulty_button.hide()
		%level_selector.hide()
	if PlayerInfo.highest_level < last_level:
		$endless_button.hide()
		
	#The player's endless highscores
	if PlayerInfo.endless_highscores:
		var highscore_str: String = "Endless highscores\n"
		for highscore in PlayerInfo.endless_highscores:
			highscore_str += "%s\n" % highscore
		$endless_highscores.text = highscore_str
	else: 
		$endless_highscores.text = ""

func _on_difficulty_button_item_selected(index: int) -> void:
	match index:
		0: PlayerInfo.difficulty = 0.75 # easy
		1: PlayerInfo.difficulty = 1.0 # normal
		2: PlayerInfo.difficulty = 1.25 # hard

func difficulty_to_index(difficulty : float) -> int:
	match difficulty:
		0.75: return 0
		1.0: return 1
		1.25: return 2
	return -1

func _on_settings_button_pressed() -> void:
	#Scene is not changed so there is no need to load the bgm again when returning to main menu
	get_tree().paused = true
	var menu = OPTION_MENU.instantiate()
	get_parent().add_child(menu)
	visible = false


func _on_story_button_pressed() -> void:
	if PlayerInfo.current_level == 0:
		get_tree().change_scene_to_file("res://tutorial.tscn")
	else:
		PlayerInfo.endless = false
		get_tree().change_scene_to_file("res://game.tscn")

func _on_endless_button_pressed() -> void:
	PlayerInfo.endless = true
	Options.load_options()
	get_tree().change_scene_to_file("res://game.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit()
	
func _on_compendium_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/compendium_stage.tscn")

func _on_credits_button_pressed() -> void:
	#Scene is not changed so there is no need to load the bgm again when returning to main menu
	get_tree().paused = true
	var menu = CREDIT_MENU.instantiate()
	get_parent().add_child(menu)
	visible = false

func _on_level_selector_item_selected(index: int) -> void:
	PlayerInfo.current_level = index
	if index in PlayerInfo.story_highscores:
		$story_highscore.text = "Level %s highest score\n%s" % [index, PlayerInfo.story_highscores[index]]
	else:
		$story_highscore.text = ""
	
func _on_unlock_all_button_pressed() -> void:
	unlock_all_press_count += 1
	if unlock_all_press_count == 10:
		PlayerInfo.highest_level = last_level + 1
		PlayerInfo.save()
		get_tree().reload_current_scene()


func _on_erase_save_button_pressed() -> void:
	%confirmation.visible = true



func _on_confirmation_button_pressed() -> void:
	PlayerInfo.delete_save()
	PlayerInfo.load_save()
	get_tree().reload_current_scene()
	%confirmation.visible = false


func _on_cancel_button_pressed() -> void:
	%confirmation.visible = false

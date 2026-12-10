extends CanvasLayer

const MAIN_MENU := "uid://ctph0yn4fj6pl"
const OPTION_MENU := preload("uid://dbtsqrdnhsgin")

var paused : bool = false
var in_pause_menu : bool = false
var player : Player

func _ready() -> void:
	$MenuButtons.visible = false
	$ColorRect.visible = false
	player = %Player

func _process(_delta: float) -> void:
	# Cannot be paused if not in game
	if not get_tree().current_scene.has_node("Player"): return
	
	if Input.is_action_just_pressed("pause"):
		#Pauses the game if it wasn't paused and show pause menu
		if !paused and !in_pause_menu:
			get_tree().paused = true
			$MenuButtons.visible = true
			$ColorRect.visible = true
			paused = true
			in_pause_menu = true
		#unpause the game if it is paused and currently in the pause menu
		elif paused and in_pause_menu:
			_on_resume_pressed()
			

func _on_main_menu_pressed() -> void:
	$"../bgm".stop()
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU)

func _on_resume_pressed() -> void:
	get_tree().paused = false
	$MenuButtons.visible = false
	$ColorRect.visible = false
	paused = false
	in_pause_menu = false

func _on_option_pressed() -> void:
	var menu = OPTION_MENU.instantiate()
	get_parent().add_child(menu)
	visible = false
	in_pause_menu = false

func toggle_in_pause_menu() -> void:
	in_pause_menu = !in_pause_menu

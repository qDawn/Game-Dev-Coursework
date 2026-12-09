extends CanvasLayer


func _ready() -> void:
	for button in $Control.get_children():
		button.pressed.connect(_on_check_button_pressed.bind(button))
		if Options.audio_option.has(button.name):
			button.button_pressed = Options.audio_option[button.name]
		else: button.button_pressed = true


func _on_check_button_pressed(button : CheckButton):
	var bus_index = AudioServer.get_bus_index(button.name)
	# skip if invalid index 
	if bus_index == -1: return
	var val = button.button_pressed
	Options.set_option_bool("audio", button.name, val)
	Options.audio_option[button.name] = val
	AudioServer.set_bus_mute(bus_index, !val)
	
func _on_return_pressed() -> void:
	get_parent().get_node("OptionMenu").show()
	queue_free()

extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for button in $Control.get_children():
		button.pressed.connect(_on_check_button_pressed.bind(button))
		if Options.particle_option.has(button.name):
			button.button_pressed = Options.particle_option[button.name]
		else: button.button_pressed = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_check_button_pressed(button : CheckButton):
	var val = button.button_pressed
	Options.set_option_bool("particle", button.name, val)
	Options.particle_option[button.name] = val
	
func _on_return_pressed() -> void:
	get_parent().get_node("OptionMenu").show()
	queue_free()

extends CanvasLayer

var buttons: Array

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	buttons = [$Blood, $Impact, $Holy, $Environment, $Explosion]
	
	for button in buttons:
		button.pressed.connect(_on_check_button_pressed.bind(button))
		if Options.particle_option.has(button.name):
			button.button_pressed = Options.particle_option[button.name]
		else: button.button_pressed = true

func _on_check_button_pressed(button : CheckButton):
	var val = button.button_pressed
	Options.set_option_bool("particle", button.name, val)
	Options.particle_option[button.name] = val
	
func _on_return_pressed() -> void:
	get_parent().get_node("OptionMenu").show()
	queue_free()

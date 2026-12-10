extends CanvasLayer

var buttons: Array

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	buttons = [$Blood, $Impact, $Holy, $Environment, $Explosion]
	for button in buttons:
		button.pressed.connect(_on_check_button_pressed.bind(button))
		#Particle is on by default and off if it is specified in config
		if Options.particle_option.has(button.name):
			button.button_pressed = Options.particle_option[button.name]
		else: button.button_pressed = true

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		_on_return_pressed()
		
func _on_check_button_pressed(button : CheckButton):
	var val = button.button_pressed
	#Change saved in config
	Options.set_option_bool("particle", button.name, val)
	Options.particle_option[button.name] = val
	
func _on_return_pressed() -> void:
	get_parent().get_node("OptionMenu").show()
	get_parent().get_node("OptionMenu").set_process(true)
	queue_free()

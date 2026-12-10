extends CanvasLayer

const DEFAULT_VOL: float = 0.5
var sliders: Array

func _ready() -> void:
	sliders = [$bgm, $sfx, $theme]
	#Every slider is connected to on_value_changed and sets sound volume values as the value stored in config
	for slider in sliders:
		slider.value_changed.connect(_on_value_changed.bind(slider))
		if Options.audio_option.has(slider.name):
			slider.value = Options.audio_option[slider.name]
		else: slider.value = DEFAULT_VOL

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		_on_return_pressed()
		
## Changes volume to given value. Current volume stored in config
func _on_value_changed(val : float, slider : HSlider):
	var bus_index = AudioServer.get_bus_index(slider.name)
	# skip if invalid index 
	if bus_index == -1: return
	#Store the change
	Options.set_option_float("audio", slider.name, val)
	Options.audio_option[slider.name] = val
	#Change volume
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(slider.name), linear_to_db(val))
	
func _on_return_pressed() -> void:
	get_parent().get_node("OptionMenu").show()
	get_parent().get_node("OptionMenu").set_process(true)
	queue_free()

func _on_bgm_reset_pressed() -> void:
	$bgm.value = DEFAULT_VOL
	_on_value_changed(DEFAULT_VOL,$bgm)

func _on_sfx_reset_pressed() -> void:
	$sfx.value = DEFAULT_VOL
	_on_value_changed(DEFAULT_VOL,$sfx)

func _on_theme_reset_pressed() -> void:
	$theme.value = DEFAULT_VOL
	_on_value_changed(DEFAULT_VOL,$theme)

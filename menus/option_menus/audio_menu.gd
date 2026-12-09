extends CanvasLayer

const DEFAULT_VOL: float = 0.5
var sliders: Array
func _ready() -> void:
	sliders = [$bgm, $sfx]
	for slider in sliders:
		slider.value_changed.connect(_on_value_changed.bind(slider))
		if Options.audio_option.has(slider.name):
			slider.value = Options.audio_option[slider.name] / 2
		else: slider.value = DEFAULT_VOL
	
func _on_value_changed(val : float, slider : HSlider):
	var bus_index = AudioServer.get_bus_index(slider.name)
	# skip if invalid index 
	if bus_index == -1: return
	#Store the change
	Options.set_option_float("audio", slider.name, val*2)
	Options.audio_option[slider.name] = val
	#Change volume
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(slider.name), linear_to_db(val))
	
func _on_return_pressed() -> void:
	get_parent().get_node("OptionMenu").show()
	queue_free()

func _on_bgm_reset_pressed() -> void:
	$Control/bgm.value = DEFAULT_VOL
	_on_value_changed(DEFAULT_VOL,$Control/bgm)

func _on_sfx_reset_pressed() -> void:
	$Control/sfx.value = DEFAULT_VOL
	_on_value_changed(DEFAULT_VOL,$Control/sfx)

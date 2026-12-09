extends CanvasLayer

func _ready() -> void:
	for slider : HSlider in $Control.get_children():
		slider.value_changed.connect(_on_value_changed.bind(slider))
		if Options.audio_option.has(slider.name):
			slider.value = Options.audio_option[slider.name]
		else: slider.value = 1
	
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
	queue_free()

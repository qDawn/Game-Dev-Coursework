# option_button_limited_length.gd
extends OptionButton

@export var max_length : int

func _ready() -> void:
	set_max_length(max_length)

func set_max_length (value:int) -> void:
	max_length = value
	if is_instance_valid(get_popup()):
		get_popup().max_size.y = value

extends Node2D

var progression: int = 1

func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if progression == 1 and PlayerInfo.get_player_direction().length() != 0:
		$Camera2D/tutorial_ui/progress2.value += 1
		if $Camera2D/tutorial_ui/progress2.value == $Camera2D/tutorial_ui/progress2.max_value:
			progression += 1
			$Camera2D/tutorial_ui/progress2.value = 0

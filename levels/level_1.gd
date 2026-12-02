extends "res://levels/level.gd"

const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")

func _ready() -> void:
	waves = [{"enemies": [{"enemy": BASIC_SHOOTER, "count": 1}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 3}]},
			]

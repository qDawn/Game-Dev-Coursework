extends "res://levels/level.gd"

const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const SPREAD_SHOOTER = preload("uid://4bjlne2f0iwv")

func _ready() -> void:
	waves = [{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 1}, {"enemy": SPREAD_SHOOTER, "count": 1}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}, {"enemy": SPREAD_SHOOTER, "count": 2}]},
			]

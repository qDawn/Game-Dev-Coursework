extends "res://levels/level.gd"

const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const SNIPER_SHOOTER = preload("uid://cjii0aebj2eeo")
const SUICIDE_BOMBER = preload("uid://darqnheyb4cf")

func _ready() -> void:
	waves = [{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": SUICIDE_BOMBER, "count": 2}]},
			{"enemies": [{"enemy": SUICIDE_BOMBER, "count": 2}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}, {"enemy": SNIPER_SHOOTER, "count": 1}]},
			{"enemies": [{"enemy": SUICIDE_BOMBER, "count": 3}]},
			{"enemies": [{"enemy": SUICIDE_BOMBER, "count": 3}]},
			]

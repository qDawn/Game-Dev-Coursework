extends "res://levels/level.gd"

const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const SPREAD_SHOOTER = preload("uid://4bjlne2f0iwv")
const SNIPER_SHOOTER = preload("uid://cjii0aebj2eeo")
const JUMP_MELEE = preload("uid://bn26uw2a530px")

func _ready() -> void:
	waves = [{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": JUMP_MELEE, "count": 1}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": JUMP_MELEE, "count": 2}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 1}, {"enemy": SPREAD_SHOOTER, "count": 1}, {"enemy": SNIPER_SHOOTER, "count": 1}]},
			]

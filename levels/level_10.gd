extends "res://levels/level.gd"

const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const JUMP_MELEE = preload("uid://bn26uw2a530px")
const SMITE_SHOOTER = preload("uid://bj6iw06pnx22b")
const BOMBER = preload("uid://c2n7pwbombth1")

func _ready() -> void:
	waves = [{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": BOMBER, "count": 1}]},
			{"enemies": [{"enemy": BOMBER, "count": 2}, {"enemy": SMITE_SHOOTER, "count": 1}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 1}, {"enemy": BOMBER, "count": 1}, {"enemy": JUMP_MELEE, "count": 2}]},
			]

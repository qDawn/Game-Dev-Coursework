extends "res://levels/level.gd"

const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const SPREAD_SHOOTER = preload("uid://4bjlne2f0iwv")
const BURST_SHOOTER = preload("uid://cwjgu1eo76ek0")
const SMITE_SHOOTER = preload("uid://bj6iw06pnx22b")

func _ready() -> void:
	waves = [{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": SMITE_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": BURST_SHOOTER, "count": 1}, {"enemy": SMITE_SHOOTER, "count": 2}]},
			{"enemies": [{"enemy": BASIC_SHOOTER, "count": 2}, {"enemy": BURST_SHOOTER, "count": 1}, {"enemy": SMITE_SHOOTER, "count": 2}]},
			]

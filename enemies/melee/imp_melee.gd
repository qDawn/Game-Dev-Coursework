extends "res://enemies/superclasses/melee_enemy.gd"

var boost: float = 1

func _ready() -> void:
	super()
	max_health = 5*boost
	current_health = max_health
	speed = 80*boost
	min_range = 30
	attack_range = 70
	damage = 3*min(boost,1.5)
	attack_cooldown = 1.2
	score = 5

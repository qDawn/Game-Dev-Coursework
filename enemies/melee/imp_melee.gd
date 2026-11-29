extends "res://enemies/superclasses/melee_enemy.gd"

func _ready() -> void:
	super()
	max_health = 5
	current_health = 5
	speed = 80
	min_range = 30
	attack_range = 70
	damage = 5
	attack_cooldown = 1.2

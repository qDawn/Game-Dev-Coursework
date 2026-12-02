extends "res://enemies/ranged/shooters/basic_shooter.gd"

class_name TutorialShooter

func _ready() -> void:
	super()
	max_health = 25
	current_health = 25
	#how close it gets to the player
	min_range = 200
	#how far it attacks from
	attack_range = 300
	#damage
	damage = 5
	#how long the ability lasts
	ability_duration = 2
	used_ability = true

func _on_defeat() -> void:
	if possessable:
		$'..'.emit_signal("enemy_died")
	else:
		$'..'.emit_signal("unpossessable_died")
	super()

func _on_possession_window_timeout() -> void:
	$'..'.emit_signal("failed_possession")
	super()

extends "res://enemies/superclasses/enemy_shooter.gd"
var ability_range : int = 500
const SPARK_PARTICLE = preload("uid://2xaovhhue8xj")
const BARRIER_BREAK_PARTICLE = preload("uid://drm25mgtuv5nn")
		
func _ready() -> void:
	title = "T̶h̶e̶ s̶t̶r̶o̶n̶g̶e̶s̶t̶ -We did not write this"
	weapon_desc = "Holy sorcery- fire projectiles from a long range."
	ability_desc = "Reflects and buffs opponent's projectiles for a period."
	desc = "NOT DONE YET"
	
	super()
	max_health = 30
	current_health = 30
	speed = 250
	min_range = 400
	attack_range = 500
	ability_cooldown = 8
	ability_duration = 3
	damage = 5
	bullet_speed = 400
	attack_cooldown = 1.5
	default_bullet = load("res://projectiles/basic_bullet_reflector.tscn")

func _process(delta : float) -> void:
	super(delta)
	if state == 'alive':
		if target:
			var distance: float = global_position.distance_to(target.global_position)
			if distance <= ability_range and $ability_cooldown.is_stopped():
				_on_ability()
		# Enemies that enter the reflection area receive the slow effect
		if not $ability_active.is_stopped():
			for body in $reflect_area.get_overlapping_bodies():
				if body != self and body.is_in_group("enemy"):
					body.emit_signal("take_effect", "slow", 0.5)
		
func _on_possession() -> void:
	super()
	ability_duration = 5
	$reflect_area.scale = Vector2(1.5,1.5)


func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	fire_bullet(direction, bullet_speed, damage, default_bullet)
	return true

func _on_ability() -> bool:
	if not super(): return false
	$reflect_area.visible = true
	$reflect_area.monitoring = true
	return true

func _on_ability_active_timeout() -> void:
	super()
	$reflect_area.visible = false
	$reflect_area.monitoring = false
	spawn_particle(BARRIER_BREAK_PARTICLE, $reflect_area.global_position, "Impact")

# Reflects projectiles that enters the reflect_area by reversing the direction.
func _on_reflect_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("projectile"):
		if is_in_group("ally") and area.attacking_group == "ally" or is_in_group("enemy") and area.attacking_group == "enemy":
			area.damage *= 1.5
			area.scale *= 1.5
			area.direction = -area.direction
			area.attacking_group = "ally" if is_in_group("enemy") else "enemy"
			area.add_to_group("reflected")
			spawn_particle(SPARK_PARTICLE, area.global_position, "Impact")
			$ability_active.start(min($ability_active.wait_time,$ability_active.time_left+0.5))

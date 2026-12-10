extends "res://enemies/superclasses/melee_enemy.gd"
const DIRT_PARTICLE = preload("uid://dns6xfl7l5dqm")
var ability_damage_bonus: float = 2
var base_speed: float = 250

func _ready() -> void:
	max_health = 30
	current_health = 30
	speed = 250
	min_range = 50
	attack_range = 150
	damage = 6
	attack_cooldown = 1
	ability_duration = 1
	score = 30
	super()

func _process(delta: float) -> void:
	super(delta)
	if not state == "possessed" and not state == "dead":
		if target and global_position.distance_to(target.global_position) > attack_range:
			_on_ability()

func _on_attack(direction: Vector2) -> bool:
	if not $ability_active.is_stopped(): return false
	return super(direction)

func _on_possession() -> void:
	base_speed *= 1.5
	$aoe.scale *= 1.1
	super()

func _on_ability() -> bool:
	if not super(): return false
	speed = base_speed*1.2
	
	$weapon.visible = false
	#sprite tween
	var leap_tween: Tween = create_tween()
	leap_tween.tween_property($sprite,"position:y",-200,ability_duration/4)
	leap_tween.tween_property($sprite,"position:y",-250,ability_duration/2)
	leap_tween.tween_property($sprite,"position:y",0,ability_duration/4)
	
	#area tween
	var area_indication_tween: Tween = create_tween()
	area_indication_tween.tween_property($aoe/Sprite2D,"self_modulate:a",0.2,ability_duration)
	area_indication_tween.tween_property($aoe/Sprite2D,"self_modulate:a",0,0.2)
	$ability_active.start()
	
	#invulnerability
	set_collision_layer_value(1,false)
	return true

func _on_ability_active_timeout() -> void:
	super()
	#reset visibility
	$weapon.visible = true
	set_collision_layer_value(1,true)
	speed = base_speed
	#If died during jump somehow
	if current_health <= 0: return
	
	spawn_particle(DIRT_PARTICLE, global_position + Vector2(0,$collision_shape.shape.get_rect().size.y / 1.8), "Environment")
	$ground_slam.play()
	
	#deal damage to all opponents and stun
	for body: Node2D in $aoe.get_overlapping_bodies():
		if body.is_in_group("ally") and is_in_group("enemy") or body.is_in_group("enemy") and is_in_group("ally"):
			body.emit_signal("take_damage", damage + ability_damage_bonus)
			if body.has_signal("take_effect"):
				body.emit_signal("take_effect","stun",1)

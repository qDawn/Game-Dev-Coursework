extends "res://enemies/superclasses/enemy_shooter.gd"

const IMP_MELEE = preload("uid://deejfa80m1uu0")
const IMP_SHOOTER = preload("uid://dgecsvfkngttb")

var summon_types: Array[Resource] = [IMP_MELEE, IMP_SHOOTER]
var summon_count: int = 1; var max_summons: int = 2
var summon_range: float = 60
var ally_tint: Color = Color(0.6, 0.8, 1.0)
var summons: Array[Enemy] = []
var boost: float = 1

func _ready() -> void:
	super()
	max_health = 25
	current_health = 25
	speed = 240
	min_range = 450
	attack_range = 600
	ability_cooldown = 10.0
	ability_duration = 1.0
	
	damage = 4
	attack_cooldown = 1.5
	default_bullet = load("res://projectiles/basic_bullet_spirit.tscn")
	#Particle area radius is changed to match summon_circle radius
	$SummonAreaParticle.set_sphere_radius($summon_circle.texture.get_height() / 8)
	score = 30

func _physics_process(delta: float) -> void:
	if not $ability_active.is_stopped(): return
	super(delta)
	if alive_summons() < max_summons and $ability_cooldown.is_stopped() and $ability_active.is_stopped() and state == 'alive': 
		_on_ability()

func alive_summons() -> int:
	var count: int = 0
	for summon in summons:
		if summon and summon.state == "alive": count += 1
	return count

func _on_attack(_direction: Vector2) -> bool:
	if not super(_direction): return false
	fire_bullet(_direction,bullet_speed,damage,default_bullet)
	return true

func summon_enitity() -> void:
	var spawn_count: int = min(summon_count, max_summons - alive_summons())
	for i in range(spawn_count):
		var scene: Resource = summon_types.pick_random()
		if not scene: return
		var summon: Node2D = scene.instantiate()
		summon.global_position = global_position + Vector2(randf_range(-summon_range,summon_range),randf_range(-summon_range,summon_range))
		summon.possessable = false
		summon.boost = boost
		if is_in_group("ally"):
			summon.remove_from_group("enemy")
			summon.add_to_group("ally")
			summon.get_node("sprite").modulate = ally_tint
		get_tree().current_scene.call_deferred("add_child",summon)
		summons.append(summon)
	$summon_sfx.play()

func _on_ability() -> bool:
	if not super(): return false
	var color : Color = Color(randf(),randf(),randf())
	$summon_circle.self_modulate = color
	#Sets particle as the same color
	$SummonAreaParticle.process_material.color = color
	var circle_tween: Tween = create_tween()
	circle_tween.tween_property($SummonAreaParticle, "emitting", true, 0)
	circle_tween.tween_property($catchphrase,"visible",true,0)
	circle_tween.tween_property($summon_circle,"self_modulate:a",1,0.5)
	circle_tween.tween_property($summon_circle,"self_modulate:a",0,0.5)
	circle_tween.tween_property($catchphrase,"visible",false,0)
	circle_tween.tween_property($SummonAreaParticle, "emitting", false, 0)
	
	return true

func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	var was_alive: bool = state == 'alive'
	super(d, pos)
	if was_alive and state == 'dead': _dismiss_summons()

## summons also vanish when a possessed summoner dies
func _exit_tree() -> void:
	_dismiss_summons()

##The summons vanish when the summoner dies (unless the player has possessed one).
func _dismiss_summons() -> void:
	for summon in summons:
		if summon: summon.queue_free()
	summons.clear()

func _on_ability_active_timeout() -> void:
	super()
	summon_enitity()

func _on_possession() -> void:
	super()
	boost = 3
	summon_count = 3
	max_summons = 6
	
func _on_defeat() -> void:
	super()
	$ability_active.stop()
	$ability_cooldown.stop()

extends "res://enemies/superclasses/enemy_shooter.gd"

const SMITE_AREA = preload("uid://o081a2w788tq")
var smite_bonus_damage: int = 15
var smite_range : int = 700
var smite_scale: Vector2 = Vector2.ONE

func _ready() -> void:
	super()
	max_health = 25
	current_health = 25
	#how fast it moves
	speed = 200
	#how close it gets to the player
	min_range = 300
	#how far it attacks from
	attack_range = 500
	#how fast it can attack
	attack_cooldown = 1.5
	#how fast its projectiles move
	bullet_speed = 500
	
	ability_cooldown = 5
	ability_duration = 1.5

	#how much damage the projectiles do
	damage = 3
	default_bullet = load("res://projectiles/basic_bullet_paper_doll.tscn")
	

func _process(delta : float) -> void:
	super(delta)
	if state == 'alive' and target:
		var distance: float = global_position.distance_to(target.global_position)
		if distance <= smite_range and $ability_cooldown.is_stopped():
			_on_ability()

func _physics_process(delta: float) -> void:
	if $ability_active.is_stopped():
		super(delta)

func _on_possession() -> void:
	super()
	smite_scale = Vector2(2,2)

func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	fire_bullet(direction, bullet_speed, damage, default_bullet)
	return true

func _on_ability() -> bool:
	if not super(): return false
	_on_take_effect("chanting",ability_duration)
	spawn_smite()

	var tween_flash: Tween = create_tween()
	tween_flash.tween_property($spell_circle,"self_modulate",Color(1,1,1,1),0.5)
	tween_flash.tween_property($spell_circle,"self_modulate",Color(1,1,1,0),0.5)
	return true

func _on_ability_active_timeout() -> void:
	super()
	$ability_sfx.stop()
	$ability_sfx.emit_signal("finished")

func spawn_smite() -> void:
	var smite: Area2D = SMITE_AREA.instantiate()
	if is_in_group("enemy"):
		smite.global_position = target.global_position + target.velocity*35
		smite.attack_group = "ally"
	else:
		smite.global_position = get_global_mouse_position()
		smite.attack_group = "enemy"
	smite.damage = damage + smite_bonus_damage
	smite.scale = smite_scale
	get_tree().current_scene.add_child(smite)

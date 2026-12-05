extends "res://enemies/superclasses/enemy_shooter.gd"

const SMITE_AREA = preload("uid://o081a2w788tq")
var smite_damage: int = 15
var smite_range : int = 700
var smite_scale: Vector2 = Vector2.ONE

func _ready() -> void:
	title = "Miko"
	weapon_desc = "Talisman wand- fires a single shot from a medium range."
	ability_desc = "Marks the ground. after a short delay, opponents caught in the area take big damage."
	desc = "You'd think that after the appearance of the 'Prophesized evil spirit' more people would start visiting her shrine.\nBut alas, it looks like it's going to be another day without any visitors or donations..."
	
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
	#how much damage the projectiles do
	damage = 3
	default_bullet = load("res://projectiles/basic_bullet_paper_doll.tscn")

func _process(delta : float) -> void:
	super(delta)
	if state == 'alive' and target:
		var distance: float = global_position.distance_to(target.global_position)
		if distance <= smite_range and $ability_cooldown.is_stopped():
			_on_ability()

func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	fire_bullet(direction, bullet_speed, damage, default_bullet)
	return true

func _on_ability() -> bool:
	if not super(): return false
	spawn_smite()
	_on_take_effect("stun", 1)
	#halo
	var tween_flash: Tween = create_tween()
	tween_flash.tween_property($spell_circle,"self_modulate",Color(1,1,1,1),0.5)
	tween_flash.tween_property($spell_circle,"self_modulate",Color(1,1,1,0),0.5)
	return true

func spawn_smite() -> void:
	var smite: Area2D = SMITE_AREA.instantiate()
	if is_in_group("enemy"):
		smite.global_position = target.global_position + target.velocity*35
		smite.attack_group = "ally"
	else:
		smite.global_position = get_global_mouse_position()
		smite.attack_group = "enemy"
	smite.scale = smite_scale
	get_tree().current_scene.add_child(smite)

extends "res://enemies/superclasses/melee_enemy.gd"

var base_damage: float = 8
var base_speed: float = 230
var reset_ability: bool = false
var cheat_death: bool = false
var default_sprite: Resource = load("res://assets/sprites/enemies/sword_taoist.png")
var ability_sprite: Resource = load("res://assets/sprites/enemies/sword_taoist_ability.png")

func _ready() -> void:
	max_health = 22
	current_health = 22
	speed = 230
	min_range = 80
	attack_range = 150
	damage = base_damage
	swing_speed = 0.05
	attack_cooldown = 1
	ability_duration = 3
	ability_cooldown = 8
	$sprite.texture = default_sprite
	score = 40
	super()

func _process(delta: float) -> void:
	super(delta)
	if attacking:#If an opponent is killed while attacking, reset the ability.
		for body: Node2D in $weapon_collision/melee_collision_area.get_overlapping_bodies():
			if body.is_in_group("ally") and is_in_group("enemy") or body.is_in_group("enemy") and is_in_group("ally"):
				if not $ability_active.is_stopped():
					if "state" in body and body.state == "dead":
						reset_ability = true

func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	reset_ability = false
	return true

func _on_ability() -> bool:
	if not super(): return false
	damage = base_damage * 2
	speed = base_speed * 1.5
	
	$sprite.texture = ability_sprite
	$weapon/spr_ability.visible = true
	return true

func _on_ability_active_timeout() -> void:
	super()
	damage = base_damage
	speed = base_speed
	$sprite.texture = default_sprite
	$weapon/spr_ability.visible = false
	$dialogue.visible = false
	
func _on_attack_end():
	super()
	if not $ability_active.is_stopped():
		if reset_ability:
			$ability_active.start()
			$attack_cooldown.stop()
		else:
			$ability_active.stop()
			_on_ability_active_timeout()

func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	if current_health - d <= 0 and not cheat_death and state == "alive": 
		current_health = d + 1
		$dialogue.visible = true
		_on_ability()
		cheat_death = true
	super(d,pos)

func _on_possession() -> void:
	super()
	base_damage *= 1.5
	base_speed *= 1.5

func _on_defeat() -> void:
	super()
	$ability_active.stop()
	_on_ability_active_timeout()
	$dialogue.visible = false

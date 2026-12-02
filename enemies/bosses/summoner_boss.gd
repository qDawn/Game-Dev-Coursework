extends "res://enemies/superclasses/enemy.gd"

var segments: int = 3
var segment: int = 3
const BASIC_BULLET = preload("uid://mq4hucp4nyfe")
const SUMMONER_ENEMY = preload("uid://d0vncwxtl6wlm")
const KATANA_ENEMY = preload("res://enemies/melee/katana_enemy.tscn")
const SPIKE_ENEMY = preload("res://enemies/melee/spike_enemy.tscn")
const BURST_SHOOTER = preload("res://enemies/ranged/shooters/burst_shooter.tscn")
const SUICIDE_BOMBER = preload("res://enemies/special/suicide_bomber.tscn")
const JUMP_MELEE = preload("res://enemies/melee/jump_melee.tscn")

var minion_types: Array[Resource] = [SUMMONER_ENEMY, KATANA_ENEMY, SPIKE_ENEMY, BURST_SHOOTER, SUICIDE_BOMBER, JUMP_MELEE]

var bullet_arms: int = 2
var fire_interval: float = 0.2
var turn_speed: float = 1.2
var bullet_speed: float = 200
var bullet_damage: float = 10

var current_minions: Array[Enemy] = []
var shield_up: bool = true
var minion_spawn_count: int = 3

var spiral_angle: float = 0
var fire_clock: float = 0

func _ready() -> void:
	super()
	possessable = false
	speed = 0
	min_range = 0
	attack_range = 0
	damage = 0
	difficulty = PlayerInfo.difficulty
	#max_health = 450 * difficulty
	max_health = 100 * difficulty
	
	current_health = max_health
	score = 2000
	$weapon.hide()
	state = "shielded"
	global_position = Vector2.ZERO
	shield_on()

func shield_on() -> void:
	shield_up = true
	$shield_spr.visible = true
	$collision_shape.call_deferred("set_disabled",true)
	summon_minions(minion_spawn_count)

func shield_off() -> void:
	shield_up = false
	$shield_spr.visible = false
	$collision_shape.call_deferred("set_disabled",false)

func _physics_process(delta: float) -> void:
	super(delta)
	if shield_up:
		var remaining: int = get_surviving_minions()
		$'../cam/ui'.show_message("%d minion%s left" % [remaining, "" if remaining == 1 else "s"], 2)
		if remaining == 0:
			shield_off()
	else:
		fire_spiral(delta)

## Method to summon minions
func summon_minions(qty: int) -> void:
	$'../cam/ui'.show_message("Take down the minions to break her shield!", 2)
	for i in range(qty):
		var minion: Enemy = minion_types.pick_random().instantiate()
		minion.global_position = Vector2(global_position.x + randf_range(-600,600), global_position.y + randf_range(-600,600))
		get_tree().current_scene.call_deferred("add_child", minion)
		minion.difficulty_scale()
		current_minions.append(minion)

##Method to get the surviving minions
func get_surviving_minions() -> int:
	var count: int = 0
	for minion in current_minions:
		if minion and minion.state == "alive": count += 1
	return count

##Method to fire bullets
func fire_spiral(delta: float) -> void:
	spiral_angle += turn_speed * delta
	fire_clock += delta
	while fire_clock >= fire_interval:
		fire_clock -= fire_interval
		for i in range(bullet_arms):
			var direction: Vector2 = Vector2.from_angle(spiral_angle + i * TAU / bullet_arms)
			shoot(direction, bullet_speed * difficulty)

func shoot(direction: Vector2, bullet_speed: float) -> void:
	var bullet = BASIC_BULLET.instantiate()
	bullet.expiry_time = 8
	bullet.global_position = global_position
	bullet.direction = direction
	bullet.damage = bullet_damage
	bullet.speed = bullet_speed
	bullet.attacking_group = "ally"
	bullet.add_to_group("boss_bullet")
	get_tree().current_scene.add_child(bullet)

func _on_take_damage(d: float) -> void:
	if shield_up: 
		_show_blocked()
		return
	super(d)
	var segment_floor: float = max_health / segments * (segment - 1)
	if current_health < segment_floor and current_health > 0:
		segment -= 1
		minion_spawn_count += 1
		bullet_arms += 1
		shield_on()
	
	if state == 'dead': $'../cam/ui'.show_message("THE BOSS HAS FALLEN", 3.0)

func _show_blocked() -> void:
	var label: Label = preload("res://ui/damage_ui.tscn").instantiate()
	label.text = "BLOCKED"
	label.global_position = global_position
	label.add_theme_color_override("font_color", Color.YELLOW)
	get_tree().root.add_child(label)

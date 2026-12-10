extends "res://enemies/superclasses/enemy.gd"

const SMITE_AREA = preload("uid://ccyp3ra11vl6l")
const LASER = preload("uid://bqa3wjbpwh3yv")
const BASIC_BULLET = preload("uid://mq4hucp4nyfe")
const enemy_types: Array[String] = ["res://enemies/ranged/shooters/basic_shooter.tscn", 
									"res://enemies/ranged/shooters/spread_shooter.tscn", 
									"res://enemies/ranged/shooters/sniper_shooter.tscn",
									"res://enemies/ranged/aoe_dot_shooter.tscn",
									"res://enemies/melee/jump_melee.tscn"]
									
var ability_on : bool = false
#Ability type can be bullet, smite or laser
var ability_type : String = ""
var phase : int = 1
var segments = 2
var min_long_attack_range : int = min(int(600 / difficulty), 600)
var target_pos : Vector2 = Vector2(0,0)
var abilities_left : Dictionary = {1:1, 2:2, 3:3, 4:4, 5:5, 6:6, 7:7}

func _ready() -> void:
	difficulty = PlayerInfo.difficulty
	max_health = max(500 * difficulty, 450)
	current_health = max_health
	speed = 70 * difficulty
	min_range = 300
	attack_range = 1000
	attack_cooldown = 1
	damage = 4
	possessable = false
	$ability_cooldown.wait_time = 6.5
	ability_duration = min(5 * difficulty, 7)
	$CrossAreaParticle.set_sphere_radius($collision_shape.shape.get_rect().size.y)
	score = 1000
	super()
	
func _process(delta: float) -> void:
	super(delta)
	if global_position.distance_to(get_target_pos()) < attack_range:
		_on_ability()
	

func _on_attack(direction: Vector2) -> bool:
	#Only do normal attacks when ability is off or difficulty is hard.
	#When difficulty is hard, bullets are shot if current ability type is not bullet. Smites are spawned if current ability type is not smite
	if (!ability_on  or difficulty > 1) and super(direction):
		# Spawns smite on player if far away
		if global_position.distance_to(get_target_pos()) > min_long_attack_range and (!ability_on or ability_type != "smite"):
			spawn_smite(get_target_pos())
		if (!ability_on or ability_type != "bullet"):
			shoot_bullets(5, 200, 250)
	return true
	
func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	#Increased damage to grand priest when attacking from closer
	var distance : float = global_position.distance_to(get_target_pos())
	if distance < 250:
		d*=1.5
	elif distance < 400:
		d*=1.25
	super(d, pos)
	if phase == 1 and current_health < int(max_health / 2):
		phase = 2
		attack_cooldown = 0.75
		$'../cam/ui'.show_message("WARNING. ENEMY ENRAGED", 3.0)
		
##Choose a random ability to perform. Phase 1 have easier abilities compared to phase 2
func _on_ability() -> bool:
	if super():
		ability_on = true
		var rand : int = get_random_ability_index()
		#Some abilities may last longer than the original ability time 
		while !$ability_active.is_stopped():
			var smite_gap : int = max(280,320 / difficulty)
			match rand:
				1: await bullet_pattern_1()
				2: await bullet_pattern_2()	
				3: await summon_enemy()
				4: await smite_pattern_1(min(5,round(3*difficulty)), smite_gap)
				5: await smite_pattern_2(5, smite_gap)
				6: await bullet_pattern_3(floor(25 * difficulty))
				7: await spawn_lasers(round(11 * difficulty))
		ability_on = false
		return true
	return false
	

## Method that returns a random valid ability index. Each ability has to be used/ignored once in order to be used again
func get_random_ability_index() -> int:
	while true:
		#Reset abilites remaining if its empty
		if abilities_left.is_empty():
			abilities_left = {1:1, 2:2, 3:3, 4:4, 5:5, 6:6, 7:7}
			
		var rand : int = abilities_left.keys().pick_random()
		# The maximum index a chosen ability can be for phase 1
		var max_phase_one = max(int(4 * difficulty),4)
		abilities_left.erase(rand)
		if phase == 1 and rand <= max_phase_one:
			return rand
		elif phase == 2 and rand >= max_phase_one:
			return rand
	#invalid index
	return -1
	
## Method that spawns a random enemy from the enemy_type list
func summon_enemy() -> void:
	await wait(3)
	if get_tree().get_nodes_in_group("enemy").size() > 3: return
	var enemy: Enemy = load(enemy_types.pick_random()).instantiate()
	enemy.global_position = Vector2(global_position.x + randf_range(-200,200), global_position.y + randf_range(-200,200))
	get_tree().current_scene.call_deferred("add_child", enemy)
	#Enemy spawned is stunned for a brief moment
	enemy.call_deferred("emit_signal", "take_effect", "stun", 0.5)
	
## Method that spawns multiple lasers. Originates from the enemy centre and spreads
func spawn_lasers(count : int):
	ability_type = "laser"
	var laser_delay : float = 0.03 / difficulty
	_on_take_effect('stun',laser_delay*count)
	var direction : Vector2 = global_position.direction_to(get_target_pos())
	# count number of lasers are spawned from the enemy. Each laser spawend with different angles
	for i in range(0, count):
		var angle : float = 2 * PI * i / count
		spawn_laser(direction.rotated(angle))
		await wait(laser_delay)
	await wait(0.4 / difficulty)
	
## Method that spawns a laser at specified direction
func spawn_laser(direction : Vector2):
	#A line is created and is extended until it reaches the wall. Line becomes the laser
	var space_state = get_world_2d().direct_space_state
	var start: Vector2 = global_position 
	var end: Vector2 = start + direction*9999
	var query = PhysicsRayQueryParameters2D.create(start, end)
	query.collision_mask = 8
	var result: Dictionary = space_state.intersect_ray(query)
	if result:
		var l: Node2D = LASER.instantiate()
		l.target_group = "ally"  
		l.damage = damage
		
		get_tree().current_scene.add_child(l)
		l.emit_signal("setup",1, start, result.position, 20)
	
## Method that spawns smites in rings that goes outwards
func smite_pattern_1(ring_count : int, smite_gap : int) -> void:
	ability_type = "smite"
	var pos : Vector2 = get_target_pos()
	spawn_smite(pos)
	# Spawns a ring of smites around the target
	for i in range(1, ring_count):
		var circum = 2 * PI * smite_gap * i
		var smite_count = int(floor(circum / smite_gap))
		
		for j in range(0, smite_count):
			var angle : float = 2 * PI * j / smite_count
			var offset : Vector2 = Vector2(smite_gap * i * cos(angle), smite_gap * i * sin(angle))
			spawn_smite(pos + offset)
		await wait(0.25 / difficulty)
	await wait(2)
	
##Method that spawns a row of smites from above and below the player. Count amount of rows of smites are spawned. 7 smites in each row
func smite_pattern_2(count : int, smite_gap : int) -> void:
	ability_type = "smite"
	var pos : Vector2 = get_target_pos()
	#Smites are spawned from below the player and goes up
	for i in range(-ceil(count/2.0), floor(count/2.0)):
		for j in range(-3,3):
			var offset : Vector2 = Vector2(j*smite_gap, i*smite_gap)
			spawn_smite(pos + offset)
		await wait(0.2 / difficulty)
		
	await wait(0.7 / difficulty)
	pos  = get_target_pos()
	#Smites are spawned from above the player and goes down
	for i in range(-ceil(count/2.0), floor(count/2.0)):
		for j in range(-3,3):
			var offset : Vector2 = Vector2(j*smite_gap, -i*smite_gap)
			spawn_smite(pos + offset)
		await wait(0.2 / difficulty)
	await wait(1)
	
## Method that spawns a smite at specified position
func spawn_smite(pos : Vector2) -> void:
	var smite : Area2D = SMITE_AREA.instantiate()
	smite.attack_group = "ally"
	smite.global_position = pos
	get_tree().current_scene.add_child(smite)
	
## Method that Spawns bullets in a pattern
func bullet_pattern_1() -> void:
	ability_type = "bullet"
	shoot_bullets(10, 230, 260)
	await wait(1)
	shoot_bullets(10, 210, 220)
	await wait(0.5)

## Method that Spawns bullets in a pattern
func bullet_pattern_2() -> void:
	ability_type = "bullet"
	shoot_bullets(7, 240, 260)
	await wait(1)
	shoot_bullets(5, 285, 295)
	await wait(0.5)

## Method that Shoots bullets in a spiral pattern
func bullet_pattern_3(bullet_num : int) -> void:
	ability_type = "bullet"
	# The initial spiral_angle is randomised for hard difficulty. Harder to avoid by standing at one spot
	var spiral_angle : float = randf_range(0, PI / bullet_num) if difficulty > 1 else 0
	for i in range(bullet_num):
		#2 Bullets are shot in opposite directions
		shoot_bullet( Vector2.from_angle(spiral_angle), 250)
		shoot_bullet( Vector2.from_angle(spiral_angle - PI), 250)
		spiral_angle += TAU / bullet_num
		await wait(0.05)
			
## Method that Shoots bullets in a cone shape
func shoot_bullets(count : int, min_speed: int, max_speed: int) -> void:
	for i in range(-ceil(count/2.0), floor(count/2.0)):
		var angle : float = PI * i / count
		var direction : Vector2 = global_position.direction_to(get_target_pos()).rotated(angle)
		var bullet_speed = randi_range(min_speed, max_speed)
		shoot_bullet(direction, bullet_speed)
	$shoot_projectile_sfx.play()

## Method that Shoots bullets at specified direction
func shoot_bullet(direction : Vector2, bullet_speed : int) -> void:
	var b = BASIC_BULLET.instantiate()
	b.global_position = $weapon/spr/origin.global_position
	b.direction = direction
	b.damage = damage
	b.speed = bullet_speed * difficulty
	b.attacking_group = "ally"
	get_tree().current_scene.add_child(b)
	$shoot_projectile_sfx.play()
	
## Method that Pauses for a brief period of time
func wait(time : float) -> void:
	await get_tree().create_timer(time).timeout

## Method that Gets the position of target if it exists. If it doesn't then returns previous position
func get_target_pos() -> Vector2:
	if target:
		target_pos = target.global_position
	return target_pos
	

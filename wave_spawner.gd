extends Timer

#bosses
const bosses: Array[Resource] = [preload("uid://wkxmxu5x27w3"), preload("uid://cpl57oxxurp1r")]

#shooters
const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const SPREAD_SHOOTER = preload("uid://4bjlne2f0iwv")
const SNIPER_SHOOTER = preload("uid://cjii0aebj2eeo")
const BURST_SHOOTER = preload("uid://cwjgu1eo76ek0")
const SMITE_SHOOTER = preload("uid://bj6iw06pnx22b")
const LAZER_ENEMY = preload("uid://cnrhv5s1314sc")
const AOE_DOT_SHOOTER = preload("uid://cgeglg8plfcut")
const BOMBER = preload("uid://c2n7pwbombth1")

const PALADIN_ENEMY = preload("uid://dkfo4df0de0hj")
const SPIKE_ENEMY = preload("uid://d2mkh4wjcesqf")
const MAGE_ENEMY = preload("uid://g6vf8ke8ux8y")

const BOULDER_ENEMY = preload("uid://dn5bowlerscen")
#melee
const JUMP_MELEE = preload("uid://bn26uw2a530px")
const KATANA_ENEMY = preload("uid://bcbyxbm1txx8i")
const HAMMER_ENEMY = preload("uid://cps8a5ofc76u7")
const REFLECT_ENEMY = preload("uid://cie7la3cjm2ma")
const SUICIDE_BOMBER = preload("uid://darqnheyb4cf")
const CLONE_ENEMY = preload("uid://cvwu0iar6767i")
#const LANCE_ENEMY = preload("uid://bcdpacwxtejuo") removed indefinitely


const enemies: Array[Dictionary] = [{"resource": BASIC_SHOOTER, "weight": 1},
									{"resource": SPREAD_SHOOTER, "weight": 1},
									{"resource": SNIPER_SHOOTER, "weight": 1},
									{"resource": SMITE_SHOOTER, "weight": 1},
									{"resource": BURST_SHOOTER, "weight": 1},
									{"resource": KATANA_ENEMY, "weight": 1},
									{"resource": HAMMER_ENEMY, "weight": 1},
									{"resource": LAZER_ENEMY, "weight": 1},
									{"resource": AOE_DOT_SHOOTER, "weight": 1},
									{"resource": BOMBER, "weight": 1},
									{"resource": SUICIDE_BOMBER, "weight": 1},
									{"resource": REFLECT_ENEMY, "weight": 1},
									{"resource": JUMP_MELEE, "weight": 1},
									{"resource": SPIKE_ENEMY, "weight": 1},
									{"resource": BOULDER_ENEMY, "weight": 1},
									{"resource": CLONE_ENEMY, "weight": 1},
									{"resource": PALADIN_ENEMY, "weight": 1},
									{"resource": MAGE_ENEMY, "weight": 1}]

									
#for testing purposes
const enemies1 :Array[Dictionary] = [{"resource": SPIKE_ENEMY, "weight": 1},
									{"resource": BASIC_SHOOTER, "weight": 1},
									]
#Restricts certain enemies in earlier waves by limiting the weight an enemy can have
var max_enemy_weight_wave_ratio : float = 0.3

# Distance from player to enemy
var min_enemy_spawn_distance : int = 500
var max_enemy_spawn_distance  : int= 1000

var rng : RandomNumberGenerator = RandomNumberGenerator.new()

var boss: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_enemy(preload("uid://cpl57oxxurp1r"))
	#3 second buffer before starting to spawn
	start(300)

func _process(_delta: float) -> void:
	if get_tree().get_nodes_in_group("enemy").filter(func(e: Enemy): return e.state == "alive").size() == 0 and time_left > 3 and not get_tree().get_first_node_in_group("boss"):
		start(3)
	if boss and not get_tree().get_nodes_in_group("boss"):
		start(3)
		
##Method for determining what types of enemies to spawn
func generate_enemies() -> void:
	var max_weight : int = 3 + int(PlayerInfo.wave/2.0)
	var total_weight : int = 0
	while total_weight < max_weight:
		# gets a random key from enemies
		var random_enemy: Dictionary = enemies.pick_random()
		var weight : int = random_enemy["weight"]
		if weight + total_weight > max_weight: continue
		total_weight += weight
		spawn_enemy(random_enemy["resource"])

#method for spawning enemies
func spawn_enemy(enemy_resource : Resource) -> void:
	var enemy: Enemy = enemy_resource.instantiate()
	PlayerInfo.mark_enemy_seen(enemy.scene_file_path.get_file().get_basename()) #Get just the enemy name from tscn file name
	enemy.global_position = get_valid_enemy_spawn_position()
	add_child(enemy)
	enemy.difficulty_scale()
	
##method for getting a valid coord to spawn an enemy
func get_valid_enemy_spawn_position() -> Vector2:
	var player_position : Vector2 = get_parent().get_node("Player").global_position
	var enemy_position :Vector2 = player_position
	var distance : float = enemy_position.distance_to(player_position)
	
	while distance < min_enemy_spawn_distance or distance > max_enemy_spawn_distance or enemy_position.y <= -600 or enemy_position.y >= 640 or enemy_position.x <= -1520 or enemy_position.x >= 1950:
		enemy_position = player_position
		enemy_position.x +=  rng.randi_range(0, max_enemy_spawn_distance) - max_enemy_spawn_distance / 2.0
		enemy_position.y += rng.randi_range(0, max_enemy_spawn_distance) - max_enemy_spawn_distance / 2.0
		distance = enemy_position.distance_to(player_position)

	return enemy_position
	
func _on_timeout() -> void:
	if not get_tree().get_first_node_in_group("boss"):
		var wave_multiplier: int = max(PlayerInfo.wave - 1,0)
		PlayerInfo.score += 50*wave_multiplier
		if PlayerInfo.wave % 4 == 0:
			#spawn a boss
			spawn_enemy(bosses.pick_random())
		else:
			generate_enemies()
			start(30)
		PlayerInfo.wave += 1

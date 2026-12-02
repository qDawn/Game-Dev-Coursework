extends Timer

#bosses
const bosses: Array[Resource] = [preload("res://enemies/bosses/summoner_boss.tscn"), preload("uid://wkxmxu5x27w3"), preload("uid://cpl57oxxurp1r")]
#ranged
const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const SPREAD_SHOOTER = preload("uid://4bjlne2f0iwv")
const SNIPER_SHOOTER = preload("uid://cjii0aebj2eeo")
const BURST_SHOOTER = preload("uid://cwjgu1eo76ek0")
const SMITE_SHOOTER = preload("uid://bj6iw06pnx22b")
const AOE_DOT_SHOOTER = preload("uid://cgeglg8plfcut")
const BOMBER = preload("uid://c2n7pwbombth1")
const SUMMONER_ENEMY = preload("uid://d0vncwxtl6wlm")
const BOULDER_ENEMY = preload("uid://dn5bowlerscen")
#melee
const JUMP_MELEE = preload("uid://bn26uw2a530px")
const KATANA_ENEMY = preload("uid://bcbyxbm1txx8i")
const HAMMER_ENEMY = preload("uid://cps8a5ofc76u7")
const REFLECT_ENEMY = preload("uid://cie7la3cjm2ma")
const SUICIDE_BOMBER = preload("uid://darqnheyb4cf")
const CLONE_ENEMY = preload("uid://cvwu0iar6767i")
const PALADIN_ENEMY = preload("uid://dkfo4df0de0hj")
const SPIKE_ENEMY = preload("uid://d2mkh4wjcesqf")

const enemies: Array[Dictionary] = [{"resource": BASIC_SHOOTER, "level_appearance": 1},
									{"resource": SPREAD_SHOOTER, "level_appearance": 1},
									{"resource": SUICIDE_BOMBER, "level_appearance": 3},
									{"resource": SNIPER_SHOOTER, "level_appearance": 3},
									{"resource": BURST_SHOOTER, "level_appearance": 5},
									{"resource": JUMP_MELEE, "level_appearance": 5},
									{"resource": SMITE_SHOOTER, "level_appearance": 7},
									{"resource": KATANA_ENEMY, "level_appearance": 7},
									{"resource": AOE_DOT_SHOOTER, "level_appearance": 9},
									{"resource": BOMBER, "level_appearance": 9},
									{"resource": SUMMONER_ENEMY, "level_appearance": 11},
									{"resource": SPIKE_ENEMY, "level_appearance": 11},
									{"resource": REFLECT_ENEMY, "level_appearance": 13},
									{"resource": BOULDER_ENEMY, "level_appearance": 13},
									{"resource": HAMMER_ENEMY, "level_appearance": 15},
									{"resource": PALADIN_ENEMY, "level_appearance": 15},
									]
const ENEMY_SPAWNER = preload("uid://dnsjvyo45hrvf")
const BOSS_EVERY: int = 5
var intermission_time: float = 3
var wave_time_limit: float = 45

@export var level: Level
var current_wave: int = 0

enum Stage {INTERMISSION, ACTIVE, BOSS}
var stage: Stage = Stage.INTERMISSION
var status_text: String = ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_begin_intermission()

func _process(_delta: float) -> void:
	match stage:
		Stage.INTERMISSION:
			status_text = "Wave %d begins in %d" % [PlayerInfo.wave, ceili(time_left)]
		Stage.ACTIVE:
			if (PlayerInfo.wave + 1) % BOSS_EVERY == 0:
				status_text = "You can feel your sins crawling up your back..."
				stop()
			else:
				status_text = "Clear the wave! (%d)" % ceili(time_left)
			if alive_enemy_count() == 0 and not get_tree().get_nodes_in_group("enemy_spawner"): _finish_wave(true)
		
		Stage.BOSS:
			status_text = ""
			if not get_tree().get_first_node_in_group("boss"): 
				_boss_defeated()

## Method for getting how many enemies are still alive.
func alive_enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemy").filter(func(e: Enemy): return e.state == "alive" and not e.is_in_group("boss")).size()

## Method for determining what types of enemies to spawn
func generate_enemies() -> void:
	var max_level_appearance : int = PlayerInfo.wave + 2
	var current_level_appearance : int = 0
	var count: int = 0
	var available_enemies: Array[Dictionary] = enemies.filter(func(e: Dictionary): return e.get("level_appearance") <= PlayerInfo.wave)
	while current_level_appearance < max_level_appearance and count <= 5:
		# gets a random key from enemies
		var random_enemy: Dictionary = available_enemies.pick_random()
		var level_appearance : int = random_enemy["level_appearance"]
		if level_appearance + current_level_appearance <= max_level_appearance: 
			current_level_appearance += level_appearance
			spawn_spawner(random_enemy["resource"])

## Method for spawning spawner
func spawn_spawner(enemy_resource : Resource) -> void:
	var enemy_spawn_ui: EnemySpawner = ENEMY_SPAWNER.instantiate()
	enemy_spawn_ui.enemy = enemy_resource
	enemy_spawn_ui.global_position = get_valid_enemy_spawn_position()
	add_child(enemy_spawn_ui)

## Method for spawning an enemy
func spawn_enemy(enemy_resource : Resource) -> void:
	var enemy: Enemy = enemy_resource.instantiate()
	enemy.global_position = get_valid_enemy_spawn_position()
	get_tree().current_scene.call_deferred("add_child",enemy)

## Method for activating spawners
func activate_spawners() -> void:
	for spawner: EnemySpawner in get_tree().get_nodes_in_group("enemy_spawner"):
		spawner.emit_signal("spawn")

## Method for getting a valid coord to spawn an enemy
func get_valid_enemy_spawn_position() -> Vector2:
	var spawn_x: float = randf_range(-800,800)
	var spawn_y: float = randf_range(-768,768)
	return Vector2(spawn_x,spawn_y)
	
func _on_timeout() -> void:
	match stage:
		Stage.INTERMISSION: 
			if PlayerInfo.wave % BOSS_EVERY == 0:
				activate_spawners()
				$"../cam/ui".show_message("THE BOSS AWAKENS", 3.0, Color.YELLOW)
				$"../cam/ui".flash_vignette()
				await get_tree().create_timer(0.1).timeout
				stage = Stage.BOSS
			else:
				activate_spawners()
				stage = Stage.ACTIVE
				start(wave_time_limit)
				#$"../cam/ui".show_message(WAVE_START_LINES.pick_random(), 3.0, Color.RED)
		Stage.ACTIVE: _finish_wave(false)

func _begin_intermission() -> void:
	stage = Stage.INTERMISSION
	if PlayerInfo.wave % BOSS_EVERY == 0: spawn_spawner(bosses.pick_random())
	else: generate_enemies()
	start(intermission_time)

func _finish_wave(cleared: bool) -> void:
	if cleared: PlayerInfo.add_score(50 * PlayerInfo.wave)
	PlayerInfo.wave += 1
	_begin_intermission()

func _boss_defeated() -> void:
	PlayerInfo.wave += 1
	$"../cam/ui".show_message("BOSS DEFEATED", 3.0, Color.YELLOW)
	_begin_intermission()

extends Timer

#bosses
const bosses: Array[Resource] = [preload("res://enemies/bosses/summoner_boss.tscn"), preload("uid://wkxmxu5x27w3"), preload("uid://cpl57oxxurp1r")]

#shooters
const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const SPREAD_SHOOTER = preload("uid://4bjlne2f0iwv")
const SNIPER_SHOOTER = preload("uid://cjii0aebj2eeo")
const BURST_SHOOTER = preload("uid://cwjgu1eo76ek0")
const SMITE_SHOOTER = preload("uid://bj6iw06pnx22b")
const AOE_DOT_SHOOTER = preload("uid://cgeglg8plfcut")
const BOMBER = preload("uid://c2n7pwbombth1")

const PALADIN_ENEMY = preload("uid://dkfo4df0de0hj")
const SPIKE_ENEMY = preload("uid://d2mkh4wjcesqf")
const SUMMONER_ENEMY = preload("uid://d0vncwxtl6wlm")

const BOULDER_ENEMY = preload("uid://dn5bowlerscen")
#melee
const JUMP_MELEE = preload("uid://bn26uw2a530px")
const KATANA_ENEMY = preload("uid://bcbyxbm1txx8i")
const HAMMER_ENEMY = preload("uid://cps8a5ofc76u7")
const REFLECT_ENEMY = preload("uid://cie7la3cjm2ma")
const SUICIDE_BOMBER = preload("uid://darqnheyb4cf")
const CLONE_ENEMY = preload("uid://cvwu0iar6767i")

const enemies: Array[Dictionary] = [{"resource": BASIC_SHOOTER, "level": 1},
									{"resource": SPREAD_SHOOTER, "level": 1},
									{"resource": SUICIDE_BOMBER, "level": 3},
									{"resource": SNIPER_SHOOTER, "level": 3},
									{"resource": BURST_SHOOTER, "level": 5},
									{"resource": JUMP_MELEE, "level": 5},
									{"resource": SMITE_SHOOTER, "level": 7},
									{"resource": KATANA_ENEMY, "level": 7},
									{"resource": AOE_DOT_SHOOTER, "level": 9},
									{"resource": BOMBER, "level": 9},
									{"resource": SUMMONER_ENEMY, "level": 11},
									{"resource": SPIKE_ENEMY, "level": 11},
									{"resource": REFLECT_ENEMY, "level": 13},
									{"resource": BOULDER_ENEMY, "level": 13},
									{"resource": HAMMER_ENEMY, "level": 15},
									{"resource": PALADIN_ENEMY, "level": 15},
									]

const ENEMY_SPAWNER = preload("uid://dnsjvyo45hrvf")

# Distance from player to enemy
var min_enemy_spawn_distance : int = 500
var max_enemy_spawn_distance  : int= 1000
var rng : RandomNumberGenerator = RandomNumberGenerator.new()
var boss: bool = false

const BOSS_EVERY: int = 5
var intermission_time: float = 5
var wave_time_limit: float = 45
var boss_prep_time: float = 5

const WAVE_START_LINES: Array[String] = ["THEY ARE COMING", "DO NOT LOOK AWAY", "SOMETHING STIRS IN THE DARK", "THE DARK IS HUNGRY", "NO ONE IS COMING TO HELP", "THEY CAN SMELL YOU"]
const BOSS_PREP_LINES: Array[Dictionary] = [
	{"at": 999.0, "title": "IMMINENT DANGER", "subtitle": "the dead will not help you now"},
	{"at": 8.0, "title": "SOMETHING VAST STIRS BELOW", "subtitle": "the floor trembles"},
	{"at": 4.5, "title": "IT IS COMING", "subtitle": ""},
	{"at": 1.8, "title": "PREPARE YOURSELF", "subtitle": ""},
]

enum Stage { INTERMISSION, ACTIVE, WAIT_CLEAR, BOSS_PREP, BOSS }
var stage: Stage = Stage.INTERMISSION
var status_text: String = ""
var prep_lines_shown: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	_begin_intermission()

func _process(_delta: float) -> void:
	match stage:
		Stage.INTERMISSION:
			status_text = "Wave %d begins in %d" % [PlayerInfo.wave, ceili(time_left)]
		Stage.ACTIVE:
			status_text = "Clear the wave! (%d)" % ceili(time_left)
			if alive_enemy_count() == 0 and not get_tree().get_nodes_in_group("enemy_spawner"):
				_finish_wave(true)
		Stage.WAIT_CLEAR:
			status_text = "Kill every last enemy... something is watching"
			if alive_enemy_count() == 0:
				_begin_boss_prep()
		Stage.BOSS_PREP:
			status_text = "THE BOSS ARRIVES IN %d" % ceili(time_left)
			while prep_lines_shown < BOSS_PREP_LINES.size() and time_left <= BOSS_PREP_LINES[prep_lines_shown]["at"]:
				var line: Dictionary = BOSS_PREP_LINES[prep_lines_shown]
				$"../cam/ui".show_message(line["title"], 3.0, Color.RED)
				prep_lines_shown += 1
		Stage.BOSS:
			status_text = ""
			if not get_tree().get_first_node_in_group("boss"):
				_boss_defeated()

func alive_enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemy").filter(func(e: Enemy): return e.state == "alive" and not e.is_in_group("boss")).size()

## Method for determining what types of enemies to spawn
func generate_enemies() -> void:
	var max_level : int = PlayerInfo.wave + 2
	var current_level : int = 0
	var count: int = 0
	var available_enemies: Array[Dictionary] = enemies.filter(func(e: Dictionary): return e.get("level") <= PlayerInfo.wave)
	while current_level < max_level and count <= 5:
		# gets a random key from enemies
		var random_enemy: Dictionary = available_enemies.pick_random()
		var level : int = random_enemy["level"]
		if level + current_level <= max_level: 
			current_level += level
			spawn_spawner(random_enemy["resource"])

##method for spawning spawner
func spawn_spawner(enemy_resource : Resource) -> void:
	var enemy_spawn_ui: EnemySpawner = ENEMY_SPAWNER.instantiate()
	enemy_spawn_ui.enemy = enemy_resource
	enemy_spawn_ui.global_position = get_valid_enemy_spawn_position()
	add_child(enemy_spawn_ui)

##method for spawning enemy
func spawn_enemy(enemy_resource : Resource) -> void:
	var enemy: Enemy = enemy_resource.instantiate()
	enemy.global_position = get_valid_enemy_spawn_position()
	get_tree().current_scene.call_deferred("add_child",enemy)

##method for activating spawners
func activate_spawners() -> void:
	for spawner: EnemySpawner in get_tree().get_nodes_in_group("enemy_spawner"):
		spawner.emit_signal("spawn")

##method for getting a valid coord to spawn an enemy
func get_valid_enemy_spawn_position() -> Vector2:
	var spawn_x: float = randf_range(-800,800)
	var spawn_y: float = randf_range(-768,768)
	return Vector2(spawn_x,spawn_y)
	
func _on_timeout() -> void:
	match stage:
		Stage.INTERMISSION: _start_wave()
		Stage.ACTIVE: _finish_wave(false)
		Stage.BOSS_PREP: _spawn_boss()

func _begin_intermission() -> void:
	stage = Stage.INTERMISSION
	generate_enemies()
	start(intermission_time)

func _start_wave() -> void:
	activate_spawners()
	stage = Stage.ACTIVE
	start(wave_time_limit)
	$"../cam/ui".show_message(WAVE_START_LINES.pick_random(), 3.0, Color.RED)

func _finish_wave(cleared: bool) -> void:
	if cleared: PlayerInfo.add_score(50 * PlayerInfo.wave)
	PlayerInfo.wave += 1
	if PlayerInfo.wave % BOSS_EVERY == 0:
		stage = Stage.WAIT_CLEAR
		stop()
		if alive_enemy_count() == 0: _begin_boss_prep()
	else:
		_begin_intermission()

func _begin_boss_prep() -> void:
	stage = Stage.BOSS_PREP
	prep_lines_shown = 0
	start(boss_prep_time)

func _spawn_boss() -> void:
	#spawn a boss
	spawn_enemy(bosses.pick_random())
	stage = Stage.BOSS
	stop()
	$"../cam/ui".show_message("THE BOSS AWAKENS", 3.0, Color.YELLOW)
	$"../cam/ui".flash_vignette()
	
func _boss_defeated() -> void:
	PlayerInfo.wave += 1
	_begin_intermission()

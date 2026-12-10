extends Timer

var bosses: Array[Dictionary]
var enemies: Array[Dictionary]
const ENEMY_SPAWNER = "res://spawnables/enemy_spawner.tscn"

const BOSS_EVERY: int = 1
var intermission_time: float = 3
var wave_time_limit: float = 45

@export var level: Level
var waves: Array[Wave]
var current_wave: Wave
var boss_prepped: bool = false
#Used to randomly pick a boss for endless mode. All types of bosses must be spawned before repeating
var bosses_left : Dictionary = {0:0, 1:1, 2:2}

enum Stage {INTERMISSION, ACTIVE, BOSS, END}
var stage: Stage = Stage.INTERMISSION
var status_text: String = ""

var wave: int = 1
var enemies_per_wave : int = 5

var battle_music: Array[String] = ["res://assets/sounds/music/basic_battle.ogg", 
									"res://assets/sounds/music/basic_battle_alt.ogg", 
									"res://assets/sounds/music/basic_battle_alt2.ogg"]
var chosen_song: AudioStream

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	chosen_song = load(battle_music.pick_random())
	$"../bgm".stream = chosen_song
	$"../bgm".stream.loop = true
	$"../bgm".play()
	
	#Loads enemy data for endless mode
	if PlayerInfo.endless:
		bosses = EnemyData.bosses
		enemies = EnemyData.enemies
	#Lodes level and wave data for selected level
	else:
		var all_levels: LevelData = load("res://levels/level_data.gd").new()
		level = all_levels.levels[PlayerInfo.current_level - 1]
		waves = level.waves
		await get_tree().create_timer(0.1).timeout
		$"../cam/ui".show_message("Level %d- %s" % [PlayerInfo.current_level, level.title], 3.0, Color.RED)
	#Starts the wave
	_begin_intermission()

func _process(_delta: float) -> void:
	match stage:
		Stage.INTERMISSION:
			if (wave) % BOSS_EVERY == 0 and PlayerInfo.endless or boss_prepped:
				status_text = "Something's not right..."
			else:
				status_text = "Wave %d begins in %d" % [wave, ceili(time_left)]

		Stage.ACTIVE:
			if (wave + 1) % BOSS_EVERY == 0 and PlayerInfo.endless:
				status_text = "You can feel your sins crawling up your back..."
				stop()
			else:
				if PlayerInfo.endless:
					status_text = "Clear the wave! (%d)" % ceili(time_left)
				else:
					status_text = "Clear the wave!"
			if alive_enemy_count() == 0 and not get_tree().get_nodes_in_group("enemy_spawner"): 
				_finish_wave()
		
		Stage.BOSS:
			status_text = "Defeat the boss!"
			if not get_tree().get_first_node_in_group("boss"): _boss_defeated()

## Method for getting how many enemies are still alive.
func alive_enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemy").filter(func(e: Enemy): return e.state == "alive").size()

## Method for determining what types of enemies to spawn
func generate_enemies() -> void:
	var max_weight : int = wave + 2
	var current_weight : int = 0
	var count: int = 0
	var available_enemies: Array[Dictionary] = enemies.filter(func(e: Dictionary): return e.get("endless_appearance") <= wave)
	#Tries to spawn random enemies until weight limit or maximum number of enemies are spawned
	while current_weight < max_weight and count <= enemies_per_wave:
		#Picks a random enemy
		var random_enemy: Dictionary = available_enemies.pick_random()
		var weight : int = random_enemy["weight"]
		#Enemy is only spawned if weight is within max limit
		if weight + current_weight <= max_weight: 
			current_weight += weight
			spawn_spawner(load(random_enemy["resource"]))

## Method for spawning spawner
func spawn_spawner(enemy_resource : PackedScene) -> void:
	var enemy_spawn_ui: EnemySpawner = load(ENEMY_SPAWNER).instantiate()
	enemy_spawn_ui.enemy = enemy_resource
	if boss_prepped:
		enemy_spawn_ui.global_position = Vector2.ZERO
	else:
		enemy_spawn_ui.global_position = get_valid_enemy_spawn_position()
	add_child(enemy_spawn_ui)

## Method for spawning an enemy
func spawn_enemy(enemy_resource : String) -> void:
	var enemy: Enemy = load(enemy_resource).instantiate()
	enemy.global_position = get_valid_enemy_spawn_position()
	get_tree().current_scene.call_deferred("add_child",enemy)

## Method for activating spawners
func activate_spawners() -> void:
	for spawner: EnemySpawner in get_tree().get_nodes_in_group("enemy_spawner"):
		spawner.emit_signal("spawn")

## Method for getting a valid coord to spawn an enemy
func get_valid_enemy_spawn_position() -> Vector2:
	var spawn_x: float = randf_range(-700,700)
	var spawn_y: float = randf_range(-600,600)
	return Vector2(spawn_x,spawn_y)
	
func _on_timeout() -> void:
	match stage:
		Stage.ACTIVE: 
			_finish_wave()
			
		Stage.INTERMISSION:
			#Play a bgm if its not endless mode
			if not PlayerInfo.endless:
				if current_wave.custom_song:
					if $"../bgm".stream != current_wave.custom_song:
						$"../bgm".stream = current_wave.custom_song
						$"../bgm".play()
				elif $"../bgm".stream != chosen_song:
					$"../bgm".stream = chosen_song
					$"../bgm".play()
					
			#Warn the player that a boss will spawn soon 
			if wave % BOSS_EVERY == 0 and PlayerInfo.endless or boss_prepped:
					activate_spawners()
					$"../cam/ui".show_message("THE BOSS AWAKENS", 4.0, Color.YELLOW)
					$"../cam/ui".flash_vignette()
					await get_tree().create_timer(0.1).timeout
					stage = Stage.BOSS
					boss_prepped = false
					return
			if PlayerInfo.endless:
				start(wave_time_limit)
			activate_spawners()
			stage = Stage.ACTIVE
			

func _begin_intermission() -> void:
	stage = Stage.INTERMISSION
	if PlayerInfo.endless:
		#Spawns random number of enemies or a boss 
		#Boss spawned every BOSS_EVERY waves
		if wave % BOSS_EVERY == 0: 
			var random_boss: Dictionary = bosses[get_random_boss()]
			spawn_spawner(load(random_boss["resource"]))
			if wave % 3 * BOSS_EVERY == 0:
				#Every time 3 bosses are killed, increase the number of enemies that can be spawned in a wave
				enemies_per_wave += 1
		else: generate_enemies()
	else:
		#Spawns the level specific enemies for the wave
		current_wave = waves.pop_front()
		if current_wave.is_boss: boss_prepped = true
		for enemy: PackedScene in current_wave.enemies:
			spawn_spawner(enemy)
		if waves.is_empty(): $"../cam/ui".show_message("FINAL WAVE INCOMING!", 3.0)
		
	start(intermission_time)

func _finish_wave() -> void:
	if not PlayerInfo.endless and waves.is_empty():
		#Player cleared the level. Transitions to vicotry screen
		stage = Stage.END
		$"..".clear_screen_projectiles()
		Engine.time_scale = 0.25
		await get_tree().create_timer(0.5).timeout
		Engine.time_scale = 1
		$"..".emit_signal("victory")
		return
	wave += 1
	# In endless mode extra score is given if the wave has been cleared faster than the time limit
	if PlayerInfo.endless:
		$"..".emit_signal("extra_endless_score", floor(time_left))
	_begin_intermission()

func _boss_defeated() -> void:
	$"../cam/ui".show_message("BOSS DEFEATED", 3.0, Color.YELLOW)
	_finish_wave()

##Returns an index which is used to select a random boss
func get_random_boss() -> int:
	while true:
		#Reset abilites remaining if its empty
		if bosses_left.is_empty():
			bosses_left = {0:0, 1:1, 2:2,}
		var rand : int = bosses_left.keys().pick_random()
		bosses_left.erase(rand)
		return rand
		
	#invalid index
	return -1

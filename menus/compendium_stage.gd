extends Node2D

var bosses: Array[Dictionary] = []
var enemies: Array[Dictionary] = []

var current_enemy: Enemy
var spawn_repeat : = false
var current_id: int = 0

@onready var enemy_list: ItemList = $CanvasLayer/enemy_list
@onready var description: Label = $CanvasLayer/Panel/ScrollContainer/description

func _ready() -> void:
	#Only enemies that has appeared in story mode levels are shown in compendium
	for enemy: Dictionary in EnemyData.enemies:
		if enemy["first_appearance"] < PlayerInfo.highest_level:
			enemy_list.add_item(enemy["title"])
			enemy_list.set_item_metadata(enemy_list.item_count - 1, enemy["title"])
			enemies.append(enemy)
	for boss: Dictionary in EnemyData.bosses:
		if boss["first_appearance"] < PlayerInfo.highest_level:
			enemy_list.add_item(boss["title"] + "- BOSS")
			enemy_list.set_item_metadata(enemy_list.item_count - 1, boss["title"])
			bosses.append(boss)
		
	if enemy_list.item_count > 0:
		enemy_list.select(0)
		_on_enemy_selected(0)

func _on_enemy_selected(index: int) -> void:
	var enemy_info: Dictionary
	if index < enemies.size():
		enemy_info = enemies[index]
	else:
		index -= enemies.size()
		enemy_info = bosses[index]
	
	var desc: String = enemy_info.get("title","")
	var weapon_desc: String = enemy_info.get("weapon_desc","")
	if weapon_desc: desc += "\nWeapon: %s" % weapon_desc
	var ability_desc: String = enemy_info.get("ability_desc","")
	if ability_desc: desc += "\nAbility: %s" % ability_desc
	desc += "\n\n%s" % enemy_info.get("desc","")
	description.text = desc
	current_id = index
	
	if "theme" in enemy_info:
		$theme_player.stream = load(enemy_info["theme"])
	else:
		$theme_player.stream = null
		
	#spawn the enemy
	if enemy_info.has("spawn_repeat"):
		#Enemy spawned again when it despawns
		spawn_repeat = true
		spawn_repeated(load(enemy_info["resource"]), index)
	else:
		spawn_preview(load(enemy_info["resource"]))

func spawn_repeated(packed: PackedScene, index : int) -> void:
	clear_preview()
	current_enemy = packed.instantiate()
	current_enemy.position = Vector2(0, 0)
	add_child(current_enemy)
	# Spawns the enemy again if it doesn't exist anymore. Stop when the selected enemy is changed
	while spawn_repeat and index == current_id:
		if !is_instance_valid(current_enemy):
			current_enemy = packed.instantiate()
			current_enemy.position = Vector2(0, 128)
			add_child(current_enemy)
		await get_tree().create_timer(1.5).timeout
	spawn_repeat = false
		
func spawn_preview(packed: PackedScene) -> void:
	clear_preview()
	current_enemy = packed.instantiate()
	current_enemy.position = Vector2(0, 0)
	add_child(current_enemy)

## Drops the previous enemy and anything it left in the room: shots, rocks, pools, beams, summons, damage numbers.
func clear_preview() -> void:
	#All enemeis except the training dummy is removed
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy != $training_dummy:
			enemy.queue_free()
	#All projectiles, spawnables and damage ui are removed
	for node in get_tree().current_scene.get_children():
		if node == self:
			continue
		if node.is_in_group("projectile") or node.is_in_group("enemy_bullet") or node.is_in_group("spawnable") or node.name == "damage_ui":
			node.visible = false
			node.queue_free()

func _on_ability_button_pressed() -> void:
	if not is_instance_valid(current_enemy):
		return
	current_enemy.get_node("ability_cooldown").stop()
	current_enemy.get_node("ability_active").stop()
	current_enemy.emit_signal("ability")

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")


func _on_theme_button_pressed() -> void:
	if $theme_player.stream: $theme_player.play()

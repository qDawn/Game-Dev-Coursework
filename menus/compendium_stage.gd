extends Node2D

const ENEMIES: Dictionary = {
	"basic_shooter": {
		"scene": preload("res://enemies/ranged/shooters/basic_shooter.tscn"),
		"title": "Devout follower",
		"weapon": "Salt shaker- fires a single shot from medium range.",
		"ability": "Increases firing speed, movement speed and grants death immunity for a period.",
		"description": "'Stop calling me a newbie!' says the Devout follower who only joined the faith a couple of days ago. 'See? Using salt to splash spirits totally works!'\n'...What do you mean I got scammed?'",
		"melee": false
	},
	"spread_shooter": {
		"scene": preload("res://enemies/ranged/shooters/spread_shooter.tscn"),
		"title": "Candle carrier",
		"weapon": "Candle- fires a spread of shots.",
		"ability": "Every third shot, the fires split into more fire!",
		"description": "",
		"melee": false
	},
	"sniper_shooter": {
		"scene": preload("res://enemies/ranged/shooters/sniper_shooter.tscn"),
		"title": "Priest",
		"weapon": "Silver cross- fires a single powerful shot from long range",
		"ability": "Increased piercing and homing bullets.",
		"description": "",
		"melee": false
	},
	"burst_shooter": {
		"scene": preload("res://enemies/ranged/shooters/burst_shooter.tscn"),
		"title": "Monk",
		"weapon": "Mala beads- fires a burst of shots from a medium range.",
		"ability": "Increases burst count, and attack speed. Can stack up to 3 times. Passive: Every attack has a 10% chance to activate the ability.",
		"description": "",
		"melee": false
	},
	"smite_shooter": {
		"scene": preload("res://enemies/ranged/shooters/smite_shooter.tscn"),
		"title": "Miko",
		"weapon": "Talisman wand- fires a single shot from a medium range.",
		"ability": "Marks the ground. after a short delay, all entities caught in the area take big damage.",
		"description": "",
		"melee": false
	},
	"lazer_enemy": {
		"scene": preload("res://enemies/ranged/lazer_enemy.tscn"),
		"title": "Lazer",
		"weapon": "Lazer- aims a beam along its weapon. The beam hits whatever is in that line.",
		"ability": "",
		"description": "",
		"melee": false
	},
	"aoe_dot_shooter": {
		"scene": preload("res://enemies/ranged/aoe_dot_shooter.tscn"),
		"title": "Holy water peddler",
		"weapon": "Holy water bottle- fires shots that leave a pool of damage over time.",
		"ability": "Throws an extra large pool of holy water.",
		"description": "",
		"melee": false
	},
	"bomber": {
		"scene": preload("res://enemies/ranged/bomber.tscn"),
		"title": "Taoist",
		"weapon": "Paper talisman- throws explosive paper talismans.",
		"ability": "Throws an extra large talisman that explodes after a delay (if not touched).",
		"description": "",
		"melee": false
	},
	"suicide_bomber": {
		"scene": preload("res://enemies/special/suicide_bomber.tscn"),
		"title": "Suicide bomber",
		"weapon": "N/A- gets close before exploding.",
		"ability": "Holy flames- cannot be possessed.",
		"description": "",
		"melee": true
	},
	"hammer_enemy": {
		"scene": preload("res://enemies/melee/hammer_enemy.tscn"),
		"title": "Hammer",
		"weapon": "Hammer- A slow, but powerful melee weapon.",
		"ability": "After charging up, slams the ground, stunning anyone within range.",
		"description": "",
		"melee": true
	},
	"katana_enemy": {
		"scene": preload("res://enemies/melee/katana_enemy.tscn"),
		"title": "Katana",
		"weapon": "Katana- a fast melee weapon.",
		"ability": "Enhances the next attack to deal double damage. On kill: instantly refreshes ability.",
		"description": "",
		"melee": true
	},
	"jump_melee": {
		"scene": preload("res://enemies/melee/jump_melee.tscn"),
		"title": "Soldier",
		"weapon": "Sword- A well-balanced melee weapon.",
		"ability": "Leaps into the air and slams down, stunning whoever it lands on and dealing damage.",
		"description": "",
		"melee": true
	},
	"reflect_enemy": {
		"scene": preload("res://enemies/melee/reflect_enemy.tscn"),
		"title": "Reflector",
		"weapon": "",
		"ability": "Reflects and buffs projectiles within range for a period.",
		"description": "",
		"melee": true
	},
	"spike_enemy": {
		"scene": preload("res://enemies/melee/spike_enemy.tscn"),
		"title": "Spike ball",
		"weapon": "Spikes- damages entities that touch it.",
		"ability": "Increases movement speed.",
		"description": "",
		"melee": false
	},
	"boulder_enemy": {
		"scene": preload("res://enemies/ranged/boulder_enemy.tscn"),
		"title": "Boulder thrower",
		"weapon": "",
		"ability": "Charges for a brief delay before launching a larger boulder.",
		"description": "",
		"melee": false
	},
	"clone_enemy": {
		"scene": preload("res://enemies/melee/clone_enemy.tscn"),
		"title": "Clone",
		"weapon": "",
		"ability": "Creates a copy of itself (maximum of 2)",
		"description": "",
		"melee": true
	},
	"mage_enemy": {
		"scene": preload("res://enemies/ranged/summoner_enemy.tscn"),
		"title": "Mage",
		"weapon": "",
		"ability": "Summons a low-hp minion.",
		"description": "",
		"melee": false
	},
	"paladin_enemy": {
		"scene": preload("res://enemies/melee/paladin_enemy.tscn"),
		"title": "Knight",
		"weapon": "Spear- a long-ranged melee weapon.",
		"ability": "Gives itself a barrier and switches to a heavier blade.",
		"description": "",
		"melee": true
	}
}

var current_enemy: Enemy
var current_id: String = ""

@onready var enemy_list: ItemList = $CanvasLayer/enemy_list
@onready var description: Label = $CanvasLayer/Panel/ScrollContainer/description

func _ready() -> void:
	var shown: Array[String] = []
	
	# Until the save exists, make the if statement obselte
	#If you dont understand that then lowkey u dumb ash
	for enemy_id in ENEMIES:
		if enemy_id in PlayerInfo.discovered:
			#shown.append(enemy_id)
			pass
		shown.append(enemy_id)
	shown.sort()
	
	for enemy_id in shown:
		enemy_list.add_item(ENEMIES[enemy_id]["title"])
		enemy_list.set_item_metadata(enemy_list.item_count - 1, enemy_id)
		
	if enemy_list.item_count > 0:
		enemy_list.select(0)
		_on_enemy_selected(0)

func _on_enemy_selected(index: int) -> void:
	current_id = enemy_list.get_item_metadata(index)
	var desc: String = "%s\nWeapon: %s\nAbility: %s\n\n%s" % [ENEMIES[current_id]["title"], ENEMIES[current_id]["weapon"], ENEMIES[current_id]["ability"], ENEMIES[current_id]["description"]]
	description.text = desc
	_spawn_preview(ENEMIES[current_id]["scene"])

func _spawn_preview(packed: PackedScene) -> void:
	_clear_preview()
	current_enemy = packed.instantiate()
	current_enemy.position = Vector2(0, 128)
	add_child(current_enemy)
	# _ready() already set this enemy's own speed. Ranged enemies hold still and shoot.
	# Melee enemies keep that speed and walk in until they are close enough to swing.
	if not ENEMIES[current_id]["melee"]:
		current_enemy.speed = 0
	# Stops enemies that cast their ability by themselves. The button turns this off.
	current_enemy.get_node("ability_cooldown").start(9999)

## Drops the previous enemy and anything it left in the room: shots, rocks, pools, beams, summons, damage numbers.
func _clear_preview() -> void:
	var keep: Array[String] = ["Camera2D", "dummy", "CanvasLayer", "walls"]
	for child in get_children():
		if child.name not in keep:
			child.queue_free()
	_clear_root_effects()
	_clear_root_effects.call_deferred()

func _clear_root_effects() -> void:
	for node in get_tree().root.get_children():
		if node == self:
			continue
		if node.is_in_group("projectile") or node.is_in_group("enemy_bullet"):
			node.queue_free()
		elif node.name in ["aoe_dot", "lazer", "damage_ui", "smite_area"]:
			node.queue_free()

func _on_ability_button_pressed() -> void:
	if not is_instance_valid(current_enemy):
		return
	current_enemy.get_node("ability_cooldown").stop()
	current_enemy.get_node("ability_active").stop()
	current_enemy.emit_signal("ability")

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")

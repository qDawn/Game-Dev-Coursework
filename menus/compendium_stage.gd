extends Node2D

var enemy_entries: Array[Dictionary] = [
	{"resource": "res://enemies/ranged/shooters/basic_shooter.tscn",
	"title": "Devout follower",
	"weapon": "Salt shaker- fires a single shot from medium range.",
	"ability": "Increases firing speed, movement speed and grants death immunity for a period.",
	"description": "'Stop calling me a newbie!' says the Devout follower who only joined the faith a couple of days ago. 'See? Using salt to splash spirits totally works!'\n'...What do you mean I got scammed?'",
	"melee": false},
	{"resource": "res://enemies/ranged/shooters/spread_shooter.tscn",
	"title": "Candle carrier",
	"weapon": "Candle- fires a spread of shots.",
	"ability": "Every third shot, the fires split into more fire!",
	"description": "Those candles, how do they never go out? Just what could they be made of?\nCandle carrier says 'That's a trade secret. But if you really wanna know, ask the holy water peddler.'",
	"melee": false},
	{"resource": "res://enemies/ranged/shooters/sniper_shooter.tscn",
	"title": "Priest",
	"weapon": "Silver cross- fires a single powerful shot from long range",
	"ability": "Increased piercing and homing bullets.",
	"description": "",
	"melee": false},
	{"resource": "res://enemies/ranged/shooters/burst_shooter.tscn",
	"title": "Monk",
	"weapon": "Mala beads- fires a burst of shots from a medium range.",
	"ability": "Increases burst count, and attack speed. Can stack up to 3 times. Passive: Every attack has a 10% chance to activate the ability.",
	"description": "",
	"melee": false},
	{"resource": "res://enemies/ranged/shooters/smite_shooter.tscn",
	"title": "Miko",
	"weapon": "Talisman wand- fires a single shot from a medium range.",
	"ability": "Marks the ground. after a short delay, all entities caught in the area take big damage.",
	"description": "You'd think that after the appearance of the 'Prophesized evil spirit' more people would start visiting her shrine.\nBut alas, it looks like it's going to be another day without any visitors or donations...",
	"melee": false},
	{
	"resource": "res://enemies/ranged/aoe_dot_shooter.tscn",
	"title": "Holy water peddler",
	"weapon": "Holy water bottle- fires shots that leave a pool of damage over time.",
	"ability": "Throws an extra large pool of holy water.",
	"description": "Ever since the hunt for the 'Prophesized evil spirit' began, their business has been booming.\nIt's just a shame that the CRS (Church's Revenue Service) has been continuously taxing them 'in the name of the lord'.",
	"melee": false},
	{"resource": "res://enemies/ranged/bomber.tscn",
	"title": "Taoist",
	"weapon": "Paper talisman- throws explosive paper talismans.",
	"ability": "Throws an extra large talisman that explodes after a delay (if not touched).",
	"description": "Folks often compliment his luscious hair and ask him what his secret is.\n'My secret? Well, there isn't really a secret. It's mostly just genetics; I don't do anything special~'",
	"melee": false},
	{"resource": "res://enemies/special/suicide_bomber.tscn",
	"title": "Suicide bomber",
	"weapon": "N/A- gets close before exploding.",
	"ability": "Holy flames- cannot be possessed.",
	"description": "'Despite how it looks', they say, 'being blessed with holy fire isn't actually too bad, you know?'.\n'People are usually so scared of getting burned that I never have to queue for anything!'\n'Though, it is kinda cold sometimes...'",
	"melee": true,
	"spawn_repeat": true},
	{
	"resource": "res://enemies/melee/hammer_enemy.tscn",
	"title": "Hammer",
	"weapon": "Hammer- A slow, but powerful melee weapon.",
	"ability": "After charging up, slams the ground, stunning anyone within range.",
	"description": "",
	"melee": true},
	{"resource": "res://enemies/melee/katana_enemy.tscn",
	"title": "Katana",
	"weapon": "Katana- a fast melee weapon.",
	"ability": "Enhances the next attack to deal double damage. On kill: instantly refreshes ability.",
	"description": "",
	"melee": true},
	{"resource": "res://enemies/melee/jump_melee.tscn",
	"title": "Soldier",
	"weapon": "Sword- A well-balanced melee weapon.",
	"ability": "Leaps into the air and slams down, stunning whoever it lands on and dealing damage.",
	"description": "You might be wondering, just how is this fighter able to hit ghosts?\n'I just pour the water that peddler sells all over my sword', he says.\n'I mean, yeah, it is kinda pricey to do it every hour, but at least it's not ME paying for it, it's the church'.",
	"melee": true},
	{"resource": "res://enemies/ranged/shooters/reflection_shooter.tscn",
	"title": "Reflector",
	"weapon": "",
	"ability": "Reflects and buffs projectiles within range for a period.",
	"description": "",
	"melee": true},
	{"resource": "res://enemies/melee/spike_enemy.tscn",
	"title": "Priest ball",
	"weapon": "Balling- damages entities that touch it.",
	"ability": "Increases movement speed.",
	"description": "'For the record', he says, 'I NEVER agreed to participate in this experiment'.\nI just can't understand why the holy lord would want something like this...",
	"melee": false},
	{"resource": "res://enemies/ranged/boulder_enemy.tscn",
	"title": "Boulder thrower",
	"weapon": "",
	"ability": "Charges for a brief delay before launching a larger boulder.",
	"description": "",
	"melee": false},
	{"resource": "res://enemies/melee/clone_enemy.tscn",
	"title": "Clone",
	"weapon": "",
	"ability": "Creates a copy of itself (maximum of 2)",
	"description": "",
	"melee": true},
	{"resource": "res://enemies/ranged/summoner_enemy.tscn",
	"title": "Summoner",
	"weapon": "Spirit watch- fires small orbs from afar that deal little damage.",
	"ability": "Summons a low-hp spirit to assist in battle.",
	"description": "The young, self-proclaimed exorcist who summons other spirits to fight for him- in the name of 'friendship' of course.\nThe church's HR department had a nightmare trying to process his application.",
	"melee": false},
	{"resource": "res://enemies/melee/paladin_enemy.tscn",
	"title": "Knight",
	"weapon": "Spear- a long-ranged melee weapon.",
	"ability": "Gives itself a barrier and switches to a heavier blade.",
	"description": "",
	"melee": true},
	]

var current_enemy: Enemy
var spawn_repeat : = false
var current_id: int = 0

@onready var enemy_list: ItemList = $CanvasLayer/enemy_list
@onready var description: Label = $CanvasLayer/Panel/ScrollContainer/description

func _ready() -> void:
	for enemy: Dictionary in enemy_entries:
		enemy_list.add_item(enemy["title"])
		enemy_list.set_item_metadata(enemy_list.item_count - 1, enemy["title"])
		
	if enemy_list.item_count > 0:
		enemy_list.select(0)
		_on_enemy_selected(0)

func _on_enemy_selected(index: int) -> void:
	var desc: String = "%s\nWeapon: %s\nAbility: %s\n\n%s" % [enemy_entries[index]["title"], enemy_entries[index]["weapon"], enemy_entries[index]["ability"], enemy_entries[index]["description"]]
	description.text = desc
	current_id = index
	
	#spawn the enemy
	if enemy_entries[index].has("spawn_repeat"):
		spawn_repeat = true
		spawn_repeated(load(enemy_entries[index]["resource"]), index)
	else:
		_spawn_preview(load(enemy_entries[index]["resource"]))

func spawn_repeated(packed: PackedScene, index : int) -> void:
	_clear_preview()
	current_enemy = packed.instantiate()
	current_enemy.position = Vector2(0, 128)
	add_child(current_enemy)
	# Spawns the enemy again if it doesn't exist anymore. Stop when the selected enemy is changed
	while spawn_repeat and index == current_id:
		if !is_instance_valid(current_enemy):
			current_enemy = packed.instantiate()
			current_enemy.position = Vector2(0, 128)
			add_child(current_enemy)
		await get_tree().create_timer(1.5).timeout
	spawn_repeat = false
		
func _spawn_preview(packed: PackedScene) -> void:
	_clear_preview()
	current_enemy = packed.instantiate()
	current_enemy.position = Vector2(0, 128)
	add_child(current_enemy)

## Drops the previous enemy and anything it left in the room: shots, rocks, pools, beams, summons, damage numbers.
func _clear_preview() -> void:
	var keep: Array[String] = ["Camera2D", "training_dummy", "CanvasLayer", "walls"]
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

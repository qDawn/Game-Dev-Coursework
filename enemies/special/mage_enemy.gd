
extends "res://enemies/superclasses/summoner_enemy.gd"

const IMP_MELEE = preload("uid://deejfa80m1uu0")
const IMP_SHOOTER = preload("uid://dgecsvfkngttb")
 
func _ready() -> void:
	super()
	summon_types.append(IMP_MELEE)
	summon_types.append(IMP_SHOOTER)
	max_health = 25
	current_health = 25
	speed = 240
	min_range = 450
	attack_range = 0
	summon_count = 2
	ability_cooldown = 10.0
	max_summons = 5

func _on_ability() -> bool:
	if not super(): return false
	$summon_circle.self_modulate = Color(randf(),randf(),randf())
	
	var circle_tween: Tween = create_tween()
	circle_tween.tween_property($catchphrase,"visible",true,0)
	circle_tween.tween_property($summon_circle,"self_modulate:a",1,0.5)
	circle_tween.tween_property($summon_circle,"self_modulate:a",0,0.5)
	circle_tween.tween_property($catchphrase,"visible",false,0)
	return true

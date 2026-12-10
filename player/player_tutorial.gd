extends "res://player/player.gd"

func _ready() -> void:
	super()
	ability_cooldown = 1
	ability_duration = 2

func _physics_process(delta: float) -> void:
	super(delta)
	if %Player.get_player_direction().length() != 0: 
		$"..".emit_signal("player_moved", delta)

func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	$"..".emit_signal("player_attacked")
	return true

func _on_ability() -> bool:
	if not super(): return false
	$"..".emit_signal("player_ability")
	return true

func _on_take_damage(_damage: int, _pos : Vector2 = global_position) -> void:
	if current_health == 1: current_health = 2
	super(_damage, _pos)

func _on_possession():
	super()
	$"..".emit_signal("possession")
	if $"..".current_hint.get("step") in [3,4] and possession_target:
		possession_target.immortal = true

func _on_cancel_possession():
	if 8 <= $"..".progression_level and $"..".progression_level <= 12: return
	if $"../next_action_timer".is_stopped() and $"..".progression_level > 12:
		super()
		$"..".emit_signal("cancel_possession")

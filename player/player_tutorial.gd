extends "res://player/player.gd"

func _ready() -> void:
	super()
	ability_cooldown = 1
	ability_duration = 2

func _physics_process(delta: float) -> void:
	super(delta)
	if PlayerInfo.get_player_direction().length() != 0: 
		$"..".emit_signal("player_moved", delta)

func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	$"..".emit_signal("player_attacked")
	return true

func _on_ability() -> bool:
	if not super(): return false
	$"..".emit_signal("player_ability")
	return true

func _on_take_damage(_damage: int) -> void:
	if PlayerInfo.current_health == 1: PlayerInfo.current_health = 2
	super(_damage)

func _on_possession():
	super()
	$"..".emit_signal("possession")

func _on_cancel_possession():
	super()
	$"..".emit_signal("cancel_possession")

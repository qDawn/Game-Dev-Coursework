extends "res://player/player.gd"

func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	$"..".emit_signal("player_attacked")
	return true

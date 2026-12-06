extends Camera2D


const ARENA_LEFT = -880
const ARENA_TOP: int = -850
const ARENA_RIGHT: int = 880
const ARENA_BOTTOM: int = 850


func _process(_delta: float) -> void:
	if get_tree().current_scene.has_node("Player"):
		global_position = %Player.global_position


func _ready() -> void:
	limit_left = ARENA_LEFT
	limit_top = ARENA_TOP
	limit_right = ARENA_RIGHT
	limit_bottom = ARENA_BOTTOM

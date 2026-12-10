extends CanvasLayer

signal health_changed
signal possession_health_changed
signal score_changed
signal ability_changed

@onready var player_health_bar: TextureProgressBar = %player_health_bar
@onready var possession_health_bar: TextureProgressBar = $possession_health_bar
@onready var score_label_raw: Label = %score_label_raw
@onready var wave_label: Label = $wave_label
@onready var next_wave_ui: Label = $next_wave_ui
@onready var boss_health_bar: TextureProgressBar = %boss_health_bar
@onready var message_label: Label = $message_label
@onready var vignette: TextureRect = $vignette

const SCORE_INCREASE_UI = preload("uid://cluut2see3vy")
var last_score: int = 0
var boss_dividers: Array[ColorRect] = []
var message_tween: Tween
var score_messages: Array[float] = []

func _ready() -> void:
	connect("health_changed",on_health_changed)
	connect("possession_health_changed", on_possession_health_changed)
	connect("score_changed",on_score_changed)
	connect("ability_changed",on_ability_changed)
	emit_signal("health_changed")

func _process(_delta: float) -> void:
	if not get_tree().current_scene.has_node("Player"): return
	
	#possession health ui
	if %Player.possession_target:
		$possession_health_bar.visible = true
		on_possession_health_changed()
	else: $possession_health_bar.visible = false
		
	#ability ui
	if not %Player.possession_target: on_ability_changed($"../../Player".get_ability_cooldown())
	else: on_ability_changed(%Player.possession_target.get_ability_cooldown())
	
	if %Player.possession_locked and Input.is_action_just_pressed("possess"):
		show_message("POSSESSION SEALED", 1.5, Color.RED)
		
	#attack ui
	if not %Player.possession_target: on_attack_changed($"../../Player".get_attack_cooldown())
	else: on_attack_changed(%Player.possession_target.get_attack_cooldown())
		
	var boss: Enemy = get_tree().get_first_node_in_group("boss")
	
	#Display time until next wave and hide boss health bar
	if not boss:
		wave_label.text = "Wave: %s" % %wave_spawner.wave
		next_wave_ui.visible = true
		boss_health_bar.visible = false
		var spawner: Node = get_node_or_null("../../wave_spawner")
		next_wave_ui.text = spawner.status_text if spawner else ""
	else:
	#Display boss health bar
		next_wave_ui.visible = false
		wave_label.text = "BOSS"
		boss_health_bar.visible = true
		boss_health_bar.value = boss_health_bar.max_value * (boss.current_health/boss.max_health)
		_update_boss_extras(boss)

#Divides the boss's health bar into segments. 
func _update_boss_extras(boss: Enemy) -> void:
	var segments: int = boss.get("segments") if boss.get("segments") else 1
	
	if boss_dividers.size() != segments - 1:
		#Remove all dividers
		for divider in boss_dividers: divider.queue_free()
		boss_dividers.clear()
		
		#Gets the boss's health bar size
		var bar_size: Vector2 = boss_health_bar.texture_progress.get_size() if boss_health_bar.texture_progress else boss_health_bar.size
		#Creates divider rects and add them to the health bar
		for i in segments - 1:
			var divider := ColorRect.new()
			divider.color = Color(0, 0, 0, 0.9)
			boss_health_bar.add_child(divider)
			boss_dividers.append(divider)
			#Sets the position of each divider so they are equally spaced out
			boss_dividers[i].position = Vector2(bar_size.x * float(i + 1) / segments - 1, bar_size.y * 0.29)
			boss_dividers[i].size = Vector2(3, bar_size.y * 0.27)
			
	#Shield indicator is shown in health bar if the boss is invulnerable
	var shielded: bool = boss.get("invulnerable") == true
	boss_health_bar.tint_progress = Color(0.45, 0.65, 1.0) if shielded else Color(1, 1, 1)

## method to display a message for a duration in the given colour
func show_message(message: String, duration: float = 3.0, colour: Color = Color.WHITE) -> void:
	message_label.text = message
	message_label.modulate = colour
	if message_tween: message_tween.kill()
	message_tween = create_tween()
	message_tween.tween_property(message_label, "self_modulate:a", 1.0, 0.35)
	message_tween.parallel().tween_property(message_label, "scale", Vector2.ONE, 0.6)
	message_tween.tween_property(message_label, "self_modulate:a", 0.0, duration)

## Method to flash a vignette on screen.
func flash_vignette(colour: Color = Color.YELLOW) -> void:
	$vignette.visible = false
	$vignette.self_modulate = colour
	$vignette.self_modulate.a = 0
	$vignette.visible = true
	var vignette_tween = create_tween()
	vignette_tween.tween_property(vignette, "self_modulate:a", 1.0, 0.5)
	vignette_tween.tween_property(vignette, "self_modulate:a", 0.0, 0.3)

## method to adjust the health ui
func on_health_changed() -> void:
	player_health_bar.value = player_health_bar.max_value * (%Player.current_health / %Player.max_health)

## method to adjust the possession health ui
func on_possession_health_changed() -> void:
	var target: Enemy = %Player.possession_target
	if target:
		possession_health_bar.value = possession_health_bar.max_value * (target.current_health/target.max_health)

## method to adjust the score ui
func on_score_changed() -> void:
	var display: Label = SCORE_INCREASE_UI.instantiate()
	display.position = Vector2(1024,60)
	display.text = "+%s" % (get_tree().current_scene.score - last_score)
	add_child(display)
	last_score = get_tree().current_scene.score
	score_label_raw.text = str(last_score)
	
## method to adjust the ability ui
func on_ability_changed(fill_fraction: float) -> void:
	$ability_bar.value = fill_fraction*100

## method to adjust the attack ui
func on_attack_changed(fill_fraction: float) -> void:
	$attack_bar.value = fill_fraction*100

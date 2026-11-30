extends CanvasLayer

signal health_changed
signal possession_health_changed
signal score_changed
signal ability_changed

@onready var player_health_bar: TextureProgressBar = %player_health_bar
@onready var possession_health_bar: TextureProgressBar = $possession_health_bar
@onready var score_label: Label = %score_label
@onready var wave_label: Label = $wave_label
@onready var next_wave_ui: Label = $next_wave_ui
@onready var boss_health_bar: TextureProgressBar = %boss_health_bar

var warning_title: Label
var warning_subtitle: Label
var vignette: TextureRect
var boss_status_label: Label
var boss_dividers: Array[ColorRect] = []
var warning_tween: Tween

func _ready() -> void:
	add_to_group("hud")
	_build_warning_nodes()
	connect("health_changed",_on_health_changed)
	connect("possession_health_changed", _on_possession_health_changed)
	connect("score_changed",_on_score_changed)
	connect("ability_changed",_on_ability_changed)
	emit_signal("health_changed")
	emit_signal("score_changed")

func _process(_delta: float) -> void:
	score_label.text = "Score  %d" % PlayerInfo.score
	
	#possession health ui
	if PlayerInfo.possession_target:
		$possession_health_bar.visible = true
		_on_possession_health_changed()
	else: $possession_health_bar.visible = false
		
	#ability ui
	if not PlayerInfo.possession_target: _on_ability_changed($"../../Player".get_ability_cooldown())
	else: _on_ability_changed(PlayerInfo.possession_target.get_ability_cooldown())
	
	if PlayerInfo.possession_locked and Input.is_action_just_pressed("possess"):
		show_warning("POSSESSION SEALED", "the dead will not answer", 1.5)
		
	var boss: Enemy = get_tree().get_first_node_in_group("boss")
	if not boss:
		wave_label.text = "Wave: %s" % PlayerInfo.wave
		next_wave_ui.visible = true
		boss_health_bar.visible = false
		boss_status_label.visible = false
		var spawner: Node = get_node_or_null("../../wave_spawner")
		next_wave_ui.text = spawner.status_text if spawner else ""
	else:
		next_wave_ui.visible = false
		wave_label.text = "BOSS"
		boss_health_bar.visible = true
		boss_health_bar.value = boss_health_bar.max_value * (boss.current_health/boss.max_health)
		_update_boss_extras(boss)

func _update_boss_extras(boss: Enemy) -> void:
	var segments: int = boss.get("segments") if boss.get("segments") else 1
	if boss_dividers.size() != segments - 1:
		for divider in boss_dividers: divider.queue_free()
		boss_dividers.clear()
		for i in segments - 1:
			var divider := ColorRect.new()
			divider.color = Color(0, 0, 0, 0.9)
			boss_health_bar.add_child(divider)
			boss_dividers.append(divider)
	var bar_size: Vector2 = boss_health_bar.texture_progress.get_size() if boss_health_bar.texture_progress else boss_health_bar.size
	for i in boss_dividers.size():
		boss_dividers[i].position = Vector2(bar_size.x * float(i + 1) / segments - 1, bar_size.y * 0.29)
		boss_dividers[i].size = Vector2(3, bar_size.y * 0.27)
	var shielded: bool = boss.get("invulnerable") == true
	boss_health_bar.tint_progress = Color(0.45, 0.65, 1.0) if shielded else Color(1, 1, 1)
	var status: String = str(boss.get("status_text") if boss.get("status_text") != null else "")
	boss_status_label.visible = status != ""
	boss_status_label.text = status
	boss_status_label.add_theme_color_override("font_color", Color(0.55, 0.75, 1.0) if shielded else Color(1.0, 0.35, 0.3))

func _build_warning_nodes() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([Color(0.6, 0, 0, 0), Color(0.6, 0, 0, 0), Color(0.75, 0, 0, 0.6)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	vignette = TextureRect.new()
	vignette.texture = texture
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.modulate.a = 0
	add_child(vignette)

	warning_title = Label.new()
	warning_title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	warning_title.offset_top = 150
	warning_title.offset_bottom = 230
	warning_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_title.add_theme_font_size_override("font_size", 56)
	warning_title.add_theme_color_override("font_color", Color(0.85, 0.05, 0.05))
	warning_title.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	warning_title.add_theme_constant_override("outline_size", 12)
	warning_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warning_title.modulate.a = 0
	add_child(warning_title)

	warning_subtitle = Label.new()
	warning_subtitle.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	warning_subtitle.offset_top = 225
	warning_subtitle.offset_bottom = 265
	warning_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_subtitle.add_theme_font_size_override("font_size", 26)
	warning_subtitle.add_theme_color_override("font_color", Color(0.8, 0.75, 0.75))
	warning_subtitle.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	warning_subtitle.add_theme_constant_override("outline_size", 8)
	warning_subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warning_subtitle.modulate.a = 0
	add_child(warning_subtitle)

	boss_status_label = Label.new()
	boss_status_label.position = Vector2(348, 128)
	boss_status_label.size = Vector2(460, 30)
	boss_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_status_label.add_theme_font_size_override("font_size", 20)
	boss_status_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	boss_status_label.add_theme_constant_override("outline_size", 8)
	boss_status_label.visible = false
	add_child(boss_status_label)

func show_warning(title: String, subtitle: String = "", duration: float = 3.0) -> void:
	warning_title.text = title
	warning_subtitle.text = subtitle
	if warning_tween: warning_tween.kill()
	warning_tween = create_tween().set_parallel(false)
	warning_title.pivot_offset = warning_title.size / 2
	warning_title.scale = Vector2(1.25, 1.25)
	warning_tween.tween_property(warning_title, "modulate:a", 1.0, 0.35)
	warning_tween.parallel().tween_property(warning_title, "scale", Vector2.ONE, 0.6)
	warning_tween.parallel().tween_property(warning_subtitle, "modulate:a", 1.0 if subtitle != "" else 0.0, 0.6)
	warning_tween.parallel().tween_property(vignette, "modulate:a", 1.0, 0.35)
	warning_tween.tween_interval(maxf(duration - 1.4, 0.2))
	warning_tween.tween_property(warning_title, "modulate:a", 0.0, 0.9)
	warning_tween.parallel().tween_property(warning_subtitle, "modulate:a", 0.0, 0.9)
	warning_tween.parallel().tween_property(vignette, "modulate:a", 0.0, 1.0)

func _on_health_changed() -> void:
	player_health_bar.value = player_health_bar.max_value * (PlayerInfo.current_health / PlayerInfo.max_health)

func _on_possession_health_changed() -> void:
	var target: Enemy = PlayerInfo.possession_target
	if target:
		possession_health_bar.value = possession_health_bar.max_value * (target.current_health/target.max_health)

func _on_score_changed() -> void:
	score_label.text = "Score  %d" % PlayerInfo.score

func _on_ability_changed(fill_fraction: float) -> void:
	$ability_bar.value = fill_fraction*100

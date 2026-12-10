extends AudioStreamPlayer2D

class_name ThemePlayer

var theme_tween: Tween
var bgm_tween: Tween

var theme_duration: float = 10

func play_theme(theme: AudioStream):
	if AudioServer.get_bus_volume_db(3) == -INF: return
	
	if theme_tween and bgm_tween:
		theme_tween.kill()
		bgm_tween.kill()
		$"../bgm".volume_db = -5
	stream = theme
	play()
	theme_tween = create_tween()
	volume_db = 0
	theme_tween.tween_property($".", "volume_db",-20,4)
	theme_tween.tween_callback(stop)
	bgm_tween = create_tween()
	$"../bgm".volume_db = -20
	bgm_tween.tween_property($"../bgm", "volume_db",-5,4)

func stop_theme():
	stop()
	if theme_tween and bgm_tween:
		theme_tween.kill()
		bgm_tween.kill()
		$"../bgm".volume_db = -5
		volume_db = -20

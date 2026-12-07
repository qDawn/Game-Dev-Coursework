extends AudioStreamPlayer2D

class_name ThemePlayer

var theme_tween: Tween
var bgm_tween: Tween

func play_theme(theme: AudioStream):
	if theme_tween and bgm_tween:
		theme_tween.kill()
		bgm_tween.kill()
		$"../bgm".volume_db = -5
	stream = theme
	play()
	theme_tween = create_tween()
	theme_tween.tween_property($".", "volume_db",0,0)
	theme_tween.tween_property($".", "volume_db",-20,5)
	bgm_tween = create_tween()
	bgm_tween.tween_property($"../bgm", "volume_db",-20,0)
	bgm_tween.tween_property($"../bgm", "volume_db",-5,5)

func stop_theme():
	stop()
	if theme_tween and bgm_tween:
		theme_tween.kill()
		bgm_tween.kill()
		$"../bgm".volume_db = -5
		volume_db = -20

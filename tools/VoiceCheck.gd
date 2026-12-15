extends Node
## Geliştirme aracı: cihazın metin okuma (TTS) seslerini listeler ve örnek replikleri okutur.
## Seslendirme kaydı olmayan sözler oyunda bu sesle okunur (Audio.voice_text).
##   godot --path . res://tools/VoiceCheck.tscn [-- --lang=en]
## (başsız modda TTS yoktur; pencereli çalıştırın)

var lang := "tr"
var vol := 0.1   # --vol=1 ile tam ses


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			lang = a.substr(7)
		if a.begins_with("--vol="):
			vol = float(a.substr(6))
	print("TTS kullanılabilir: ", Audio.tts_available())
	if not Audio.tts_available():
		get_tree().quit()
		return
	for l in ["tr", "en"]:
		print("%s sesleri: %s" % [l, DisplayServer.tts_get_voices_for_language(l)])
	var said := 0
	for key in ["ui.lets_mix", "water", "steam", "ui.discover", "fact.steam"]:
		var text := Audio.voice_text(key, lang)
		print("  %s -> %s" % [key, text])
	SaveManager.use_test_storage("voicecheck")
	SaveManager.data.settings.lang = lang
	Loc.lang = lang
	SaveManager.data.settings.sfx_vol = vol
	Audio.say_seq(["ui.lets_mix", "water", "ui.discover", "steam", "fact.steam"])
	var t := 0.0
	while t < 20.0:
		await get_tree().create_timer(0.25).timeout
		t += 0.25
		if DisplayServer.tts_is_speaking():
			said += 1
		elif said > 0 and not Audio._tts_busy:
			break
	print("konuşma süresi ~%.1f sn" % (said * 0.25))
	SaveManager.cleanup_test_storage()
	get_tree().quit()

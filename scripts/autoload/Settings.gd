extends Node
## Ayarlar + günlük oyun süresi takibi (Ebeveyn Alanı'ndaki süre hatırlatıcı).

signal time_up
signal settings_changed

const TIME_OPTIONS := [0, 15, 30, 45, 60]

var _accum := 0.0
var _focused := true
var _time_up_sent := false
var tracking_enabled := true


func _ready() -> void:
	apply_profile_settings()
	SaveManager.profile_changed.connect(apply_profile_settings)


## Etkin profilin dil ayarını uygular (profil değişince de çağrılır).
func apply_profile_settings() -> void:
	_time_up_sent = false
	_accum = 0.0
	var lang: String = SaveManager.setting("lang")
	if lang == "" or not GameData.languages.has(lang):
		lang = "tr" if OS.get_locale_language() == "tr" else "en"
		SaveManager.set_setting("lang", lang)
	Loc.set_language(lang)
	settings_changed.emit()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			_focused = false
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			_focused = true


func _process(delta: float) -> void:
	if not tracking_enabled or not _focused:
		return
	# Arka plandan dönüşte ilk karenin delta'sı dakikalar olabilir: oyun süresine sayılmasın.
	_accum += minf(delta, 1.0)
	if _accum >= 5.0:
		var day := today()
		var pt: Dictionary = SaveManager.data.playtime
		pt[day] = float(pt.get(day, 0.0)) + _accum
		_accum = 0.0
		_trim_playtime()
		SaveManager.mark_dirty()
		check_time_limit()


func check_time_limit() -> void:
	if is_time_up():
		if not _time_up_sent:
			_time_up_sent = true
			time_up.emit()
	else:
		_time_up_sent = false


func is_time_up() -> bool:
	var limit := time_limit_min()
	if limit <= 0:
		return false
	var allowed := (limit + bonus_today_min()) * 60.0
	return played_today_sec() >= allowed


static func today() -> String:
	return Time.get_date_string_from_system()


func played_today_sec() -> float:
	return float(SaveManager.data.playtime.get(today(), 0.0)) + _accum


func bonus_today_min() -> int:
	return int(SaveManager.data.bonus_time.get(today(), 0))


func extend_today(minutes: int) -> void:
	SaveManager.data.bonus_time = {today(): bonus_today_min() + minutes}
	SaveManager.mark_dirty()
	_time_up_sent = false


func _trim_playtime() -> void:
	# Sadece son 14 günü tut.
	var pt: Dictionary = SaveManager.data.playtime
	if pt.size() <= 14:
		return
	var keys := pt.keys()
	keys.sort()
	for i in keys.size() - 14:
		pt.erase(keys[i])


func time_limit_min() -> int:
	return int(SaveManager.setting("time_limit_min"))


func set_time_limit(minutes: int) -> void:
	SaveManager.set_setting("time_limit_min", minutes)
	_time_up_sent = false
	settings_changed.emit()


func set_language(lang: String) -> void:
	SaveManager.set_setting("lang", lang)
	Loc.set_language(lang)
	settings_changed.emit()


func bilingual() -> bool:
	return bool(SaveManager.setting("bilingual"))


func set_bilingual(on: bool) -> void:
	SaveManager.set_setting("bilingual", on)
	settings_changed.emit()


func music_vol() -> float:
	return float(SaveManager.setting("music_vol"))


func sfx_vol() -> float:
	return float(SaveManager.setting("sfx_vol"))


func set_music_vol(v: float) -> void:
	SaveManager.set_setting("music_vol", clampf(v, 0.0, 1.0))
	settings_changed.emit()


func set_sfx_vol(v: float) -> void:
	SaveManager.set_setting("sfx_vol", clampf(v, 0.0, 1.0))
	settings_changed.emit()


func device_voice() -> bool:
	return bool(SaveManager.setting("device_voice"))


func set_device_voice(on: bool) -> void:
	SaveManager.set_setting("device_voice", on)
	settings_changed.emit()


func vibration() -> bool:
	return bool(SaveManager.setting("vibration"))


func set_vibration(on: bool) -> void:
	SaveManager.set_setting("vibration", on)
	settings_changed.emit()


## Kısa dokunsal geri bildirim (yalnızca mobilde etkili).
func vibrate(ms: int) -> void:
	if vibration() and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
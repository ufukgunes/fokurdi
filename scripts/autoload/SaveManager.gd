extends Node
## Kayıt: user://save.json (sürümlü şema). İlerleme ile ilgili tüm okuma/yazma buradan geçer.

signal changed
signal discovered_item(id: String)
signal stars_changed(total: int)
signal hints_changed(total: int)

const SAVE_PATH := "user://save.json"
const VERSION := 1
const START_HINTS := 3

var path: String = SAVE_PATH
var data: Dictionary = {}
var autosave := true
var _dirty := false
var _save_timer := 0.0


func _ready() -> void:
	load_game()


static func default_data() -> Dictionary:
	return {
		"version": VERSION,
		"discovered": [],          # temel olmayan keşifler, keşif sırasıyla
		"discovery_log": {},       # id -> unix zamanı
		"made_counts": {},         # id -> kaç kez yapıldı (en sevdiği öğe için)
		"stars": 0,
		"hints": START_HINTS,
		"hint_levels": {},         # id -> 0..3
		"orders_done": [],
		"active_order": "",
		"color_done": [],
		"active_color_order": "",
		"wardrobe": {"owned": [], "equipped": ""},
		"owned_packs_cache": [],   # ürün id'leri; asıl doğrulama mağazadan
		"tutorial": 0,
		"last_login_day": "",
		"playtime": {},            # "YYYY-MM-DD" -> saniye
		"bonus_time": {},          # "YYYY-MM-DD" -> ek dakika
		"badges": [],
		"settings": {
			"lang": "",
			"bilingual": false,
			"time_limit_min": 0,
			"music_vol": 0.7,
			"sfx_vol": 1.0,
			"vibration": true,
		},
	}


## Eski/eksik kayıtları güncel şemaya taşır.
static func migrate(raw: Dictionary) -> Dictionary:
	var d := default_data()
	_merge_into(d, raw)
	var v := int(raw.get("version", 0))
	# v0 -> v1: ileride burada alan dönüştürmeleri yapılır.
	if v < VERSION:
		d["version"] = VERSION
	# JSON sayıları float döner; tamsayı alanları düzelt.
	for k in ["stars", "hints", "tutorial"]:
		d[k] = int(d[k])
	d.settings.time_limit_min = int(d.settings.time_limit_min)
	return d


static func _merge_into(target: Dictionary, src: Dictionary) -> void:
	for k in src.keys():
		if target.has(k) and target[k] is Dictionary and src[k] is Dictionary:
			if k in ["settings", "wardrobe"]:
				_merge_into(target[k], src[k])
			else:
				target[k] = src[k]
		elif target.has(k):
			if typeof(target[k]) == typeof(src[k]) or (target[k] is int and src[k] is float) or (target[k] is float and src[k] is int):
				target[k] = src[k]
		else:
			target[k] = src[k]


func load_game() -> void:
	data = default_data()
	var parsed := _read_json(path)
	if parsed.is_empty() and FileAccess.file_exists(path + ".bak"):
		# Ana kayıt bozuk/eksik: bir önceki sağlam kayda dön (çocuğun keşifleri kaybolmasın).
		parsed = _read_json(path + ".bak")
		if not parsed.is_empty():
			push_warning("Kayıt bozuk; yedekten geri yüklendi.")
	if not parsed.is_empty():
		data = migrate(parsed)
	changed.emit()


static func _read_json(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


func save_now() -> void:
	_dirty = false
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Kayıt yazılamadı: %s" % FileAccess.get_open_error())
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	if FileAccess.file_exists(path):
		# Mevcut sağlam kayıt yedeğe taşınır; yeni kayıt yazılırken bir şey olursa yedek kalır.
		if not _read_json(path).is_empty():
			if FileAccess.file_exists(path + ".bak"):
				DirAccess.remove_absolute(path + ".bak")
			DirAccess.rename_absolute(path, path + ".bak")
		else:
			DirAccess.remove_absolute(path)
	DirAccess.rename_absolute(tmp, path)


func mark_dirty() -> void:
	_dirty = true
	changed.emit()


func reset_progress() -> void:
	var keep_settings: Dictionary = data.settings.duplicate(true)
	var keep_packs: Array = data.owned_packs_cache.duplicate()
	data = default_data()
	data.settings = keep_settings
	data.owned_packs_cache = keep_packs
	mark_dirty()
	save_now()
	if FileAccess.file_exists(path + ".bak"):
		DirAccess.remove_absolute(path + ".bak")
	stars_changed.emit(0)
	hints_changed.emit(int(data.hints))


func _process(delta: float) -> void:
	if _dirty and autosave:
		_save_timer += delta
		if _save_timer > 1.0:
			_save_timer = 0.0
			save_now()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _dirty and autosave:
			save_now()


# ------------------------------------------------------------- ilerleme API

func is_known(id: String) -> bool:
	return GameData.is_base(id) or data.discovered.has(id)


func discovered_count(pack: String = "") -> int:
	if pack == "":
		return data.discovered.size()
	var n := 0
	for id in data.discovered:
		if GameData.pack_of(id) == pack:
			n += 1
	return n


## true dönerse yeni keşif.
func discover(id: String) -> bool:
	note_made(id)
	if is_known(id):
		return false
	data.discovered.append(id)
	data.discovery_log[id] = int(Time.get_unix_time_from_system())
	mark_dirty()
	discovered_item.emit(id)
	return true


func note_made(id: String) -> void:
	data.made_counts[id] = int(data.made_counts.get(id, 0)) + 1
	mark_dirty()


func stars() -> int:
	return int(data.stars)


func add_stars(n: int) -> void:
	data.stars = stars() + n
	mark_dirty()
	stars_changed.emit(stars())


func spend_stars(n: int) -> bool:
	if stars() < n:
		return false
	data.stars = stars() - n
	mark_dirty()
	stars_changed.emit(stars())
	return true


func hints() -> int:
	return int(data.hints)


func add_hints(n: int) -> void:
	data.hints = hints() + n
	mark_dirty()
	hints_changed.emit(hints())


func use_hint() -> bool:
	if hints() <= 0:
		return false
	data.hints = hints() - 1
	mark_dirty()
	hints_changed.emit(hints())
	return true


func hint_level(id: String) -> int:
	return int(data.hint_levels.get(id, 0))


func set_hint_level(id: String, level: int) -> void:
	data.hint_levels[id] = level
	mark_dirty()


func tutorial_step() -> int:
	return int(data.tutorial)


func set_tutorial_step(step: int) -> void:
	data.tutorial = step
	mark_dirty()


## Günün ilk girişinde true döner (ipucu hediyesi için).
func check_daily_login(today: String) -> bool:
	if data.last_login_day == today:
		return false
	var first_ever: bool = data.last_login_day == ""
	data.last_login_day = today
	mark_dirty()
	return not first_ever


func owns_hat(id: String) -> bool:
	return data.wardrobe.owned.has(id)


func give_hat(id: String) -> void:
	if not owns_hat(id):
		data.wardrobe.owned.append(id)
		mark_dirty()


func equip_hat(id: String) -> void:
	data.wardrobe.equipped = id
	mark_dirty()


func equipped_hat() -> String:
	return data.wardrobe.equipped


func setting(key: String):
	return data.settings.get(key)


func set_setting(key: String, value) -> void:
	data.settings[key] = value
	mark_dirty()

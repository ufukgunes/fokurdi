extends Node
## Kayıt: çocuk başına bir dosya (user://save.json = ilk profil, user://save_<id>.json = diğerleri)
## + cihaz dosyası user://device.json (profil listesi ve satın alımlar: tüm çocuklar için ortak).
## İlerleme ile ilgili tüm okuma/yazma buradan geçer.

signal changed
signal profile_changed
signal discovered_item(id: String)
signal stars_changed(total: int)
signal hints_changed(total: int)

const SAVE_PATH := "user://save.json"
const VERSION := 1
const START_HINTS := 3

const DEVICE_PATH := "user://device.json"
const MAX_PROFILES := 3
const AVATARS := ["🦊", "🐼", "🐸", "🦁", "🐨", "🐯", "🐙", "🦄"]

var path: String = SAVE_PATH
var data: Dictionary = {}
var device_path: String = DEVICE_PATH
var save_prefix := "user://save"
var device: Dictionary = {}
var autosave := true
var _dirty := false
var _save_timer := 0.0


func _ready() -> void:
	load_device()
	path = profile_path(active_profile())
	load_game()
	# Eski sürümden gelen satın alımları cihaz dosyasına taşı.
	var legacy: Array = data.get("owned_packs_cache", [])
	for pid in legacy:
		if not device.owned_packs_cache.has(pid):
			device.owned_packs_cache.append(pid)
	if not legacy.is_empty():
		data.owned_packs_cache = []
		save_device()


## Testler/araçlar gerçek kayıtlara dokunmasın diye ayrı dosyalar kullanır.
func use_test_storage(prefix: String) -> void:
	autosave = false
	device_path = "user://%s_device.json" % prefix
	save_prefix = "user://%s_save" % prefix
	path = profile_path("p1")
	device = default_device()
	data = default_data()


func cleanup_test_storage() -> void:
	var files: Array = [device_path, device_path + ".bak", device_path + ".tmp"]
	for i in range(1, MAX_PROFILES + 2):
		var p := profile_path("p%d" % i)
		files.append_array([p, p + ".bak", p + ".tmp"])
	for p in files:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


# ------------------------------------------------------------- profiller

static func default_device() -> Dictionary:
	return {
		"version": 1,
		"active": "p1",
		"profiles": [{"id": "p1", "avatar": AVATARS[0]}],
		"owned_packs_cache": [],   # ürün id'leri; asıl doğrulama mağazadan (tüm çocuklar için ortak)
	}


func load_device() -> void:
	device = default_device()
	var raw := read_json_with_backup(device_path)
	for k in raw:
		if device.has(k) and typeof(device[k]) == typeof(raw[k]):
			device[k] = raw[k]
	if raw.is_empty():
		# Cihaz dosyası ve yedeği yok/bozuk: diskteki çocuk kayıtlarından profil listesini yeniden kur.
		var first_av: String = String(read_json_with_backup(profile_path("p1")).get("avatar", ""))
		if first_av != "":
			device.profiles[0].avatar = first_av
		for i in range(2, MAX_PROFILES + 1):
			var id := "p%d" % i
			if FileAccess.file_exists(profile_path(id)) or FileAccess.file_exists(profile_path(id) + ".bak"):
				var saved := read_json_with_backup(profile_path(id))
				var av: String = String(saved.get("avatar", ""))
				device.profiles.append({"id": id, "avatar": av if av != "" else AVATARS[(i - 1) % AVATARS.size()]})
	if device.profiles.is_empty():
		device.profiles = default_device().profiles


func save_device() -> void:
	write_json_safely(device_path, device)


func profiles() -> Array:
	return device.profiles


func active_profile() -> String:
	return String(device.get("active", "p1"))


func profile(id: String) -> Dictionary:
	for p in device.profiles:
		if p.id == id:
			return p
	return {}


func avatar() -> String:
	return String(profile(active_profile()).get("avatar", AVATARS[0]))


## İlk profil eski sürümle uyumlu olarak user://save.json kullanır.
func profile_path(id: String) -> String:
	return save_prefix + ".json" if id == "p1" else "%s_%s.json" % [save_prefix, id]


func switch_profile(id: String) -> void:
	if profile(id).is_empty():
		return
	if _dirty or autosave:
		save_now()
	device.active = id
	save_device()
	path = profile_path(id)
	load_game()
	profile_changed.emit()
	stars_changed.emit(stars())
	hints_changed.emit(hints())


## Yeni profil ekler; ayarlar (dil, süre, ses) etkin profilden kopyalanır. Dolu ise "" döner.
func add_profile(av: String = "") -> String:
	if device.profiles.size() >= MAX_PROFILES:
		return ""
	var n := 1
	while not profile("p%d" % n).is_empty():
		n += 1
	var id := "p%d" % n
	if av == "":
		av = unused_avatar()
	device.profiles.append({"id": id, "avatar": av})
	save_device()
	var fresh := default_data()
	fresh.settings = data.settings.duplicate(true)
	fresh.avatar = av
	write_json_safely(profile_path(id), fresh)
	return id


func delete_profile(id: String) -> bool:
	if device.profiles.size() <= 1 or profile(id).is_empty():
		return false
	var p := profile_path(id)
	for file in [p, p + ".bak", p + ".tmp"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	device.profiles.erase(profile(id))
	save_device()
	if active_profile() == id:
		_dirty = false
		device.active = device.profiles[0].id
		save_device()
		path = profile_path(active_profile())
		load_game()
		profile_changed.emit()
		stars_changed.emit(stars())
		hints_changed.emit(hints())
	return true


func set_avatar(id: String, av: String) -> void:
	var p := profile(id)
	if not p.is_empty():
		p.avatar = av
		save_device()
		# Kopyası çocuğun kendi kaydında da dursun
		if id == active_profile():
			data.avatar = av
			mark_dirty()
		else:
			var d := _read_json(profile_path(id))
			if not d.is_empty():
				d.avatar = av
				write_json_safely(profile_path(id), d)


func unused_avatar() -> String:
	var used: Array = []
	for p in device.profiles:
		used.append(p.avatar)
	for a in AVATARS:
		if not used.has(a):
			return a
	return AVATARS[0]


## Profil özeti (Ebeveyn Alanı için): {discovered, stars}
func profile_summary(id: String) -> Dictionary:
	var d := data if id == active_profile() else migrate(_read_json(profile_path(id)))
	set_aside_unknown(d, GameData.items)
	return {"discovered": d.discovered.size(), "stars": int(d.stars)}


func owned_packs() -> Array:
	return device.owned_packs_cache


static func default_data() -> Dictionary:
	return {
		"version": VERSION,
		"discovered": [],          # temel olmayan keşifler, keşif sırasıyla
		"discovery_log": {},       # id -> unix zamanı
		"made_counts": {},         # id -> kaç kez yapıldı (en sevdiği öğe için)
		"stars": 0,
		"hints": START_HINTS,
		"hint_levels": {},         # id -> 0..3
		"avatar": "",              # profil avatarının kopyası (cihaz dosyası kaybolursa geri kurmak için)
		"orders_done": [],
		"active_order": "",
		"color_done": [],
		"active_color_order": "",
		"wardrobe": {"owned": [], "equipped": ""},
		"owned_packs_cache": [],   # eski sürüm alanı; artık device.json'da
		"tutorial": 0,
		"last_login_day": "",
		"playtime": {},            # "YYYY-MM-DD" -> saniye
		"bonus_time": {},          # "YYYY-MM-DD" -> ek dakika
		"badges": [],
		"book_seen": [],         # kitapta bilgi kartı açılmış keşifler ("yeni" işareti için)
		"unknown_discovered": [], # bu sürümde olmayan keşifler (silinmez; içerik geri gelirse geri alınır)
		# Kapalı test gözlemi (spec 12), yalnız bu cihazda: laboratuvarın ilk açılışı (unix sn; -1 = ölçüm
		# eklenmeden önce oynanmış, bilinmiyor), karışım ve tarifsiz karışım (hapşırık) sayısı, kullanılan ipucu.
		"stats": {"first_open": 0, "mixes": 0, "sneezes": 0, "hints_used": 0},
		"settings": {
			"lang": "",
			"bilingual": false,
			"time_limit_min": 0,
			"music_vol": 0.7,
			"sfx_vol": 1.0,
			"vibration": true,
			"device_voice": true,   # kayıt yoksa cihazın metin okuma sesi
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
			if k in ["settings", "wardrobe", "stats"]:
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
	var parsed := read_json_with_backup(path)
	if not parsed.is_empty():
		data = migrate(parsed)
	if set_aside_unknown(data, GameData.items):
		_dirty = true
	# Avatarın kopyası çocuğun kaydında da tutulur (eski kayıtlarda boştur).
	if String(data.get("avatar", "")) != avatar():
		data.avatar = avatar()
		_dirty = true
	changed.emit()


## Başka bir içerik sürümünden kalan keşifleri (öğe kaldırıldı/adı değişti) sayaçlardan çıkarır ama silmez:
## kenara konanlar, öğe yeniden tanınınca (ör. yedekten dönüş) listeye geri döner. Değişiklik olduysa true.
static func set_aside_unknown(d: Dictionary, items: Dictionary) -> bool:
	var stash: Array = d.get("unknown_discovered", [])
	var keep: Array = []
	var changed := false
	for id in d.discovered:
		if items.has(id):
			if not keep.has(id):
				keep.append(id)
		else:
			changed = true
			if not stash.has(id):
				stash.append(id)
	for id in stash.duplicate():
		if items.has(id):
			changed = true
			stash.erase(id)
			if not keep.has(id):
				keep.append(id)
	d.discovered = keep
	d.unknown_discovered = stash
	return changed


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
	if not write_json_safely(path, data):
		_dirty = true  # bir sonraki otomatik kayıtta yeniden dene


## Güvenli yazma: geçici dosyaya yaz, geri okuyup doğrula, sağlam eski dosyayı .bak yap, sonra yerine koy.
## Yazma yarıda kalırsa (pil bitti, disk doldu) eski kayıt ya da yedeği her zaman sağlam kalır.
static func write_json_safely(p: String, d: Dictionary) -> bool:
	var tmp := p + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Kayıt yazılamadı: %s (%s)" % [p, FileAccess.get_open_error()])
		return false
	f.store_string(JSON.stringify(d, "	"))
	f.close()
	if _read_json(tmp).is_empty():
		push_error("Kayıt doğrulanamadı (disk dolu olabilir): " + p)
		DirAccess.remove_absolute(tmp)
		return false
	if FileAccess.file_exists(p):
		if not _read_json(p).is_empty():
			if FileAccess.file_exists(p + ".bak"):
				DirAccess.remove_absolute(p + ".bak")
			DirAccess.rename_absolute(p, p + ".bak")
		else:
			DirAccess.remove_absolute(p)
	return DirAccess.rename_absolute(tmp, p) == OK


## Ana dosya bozuk/eksikse bir önceki sağlam kopyaya (.bak) döner.
static func read_json_with_backup(p: String) -> Dictionary:
	var parsed := _read_json(p)
	if parsed.is_empty() and FileAccess.file_exists(p + ".bak"):
		parsed = _read_json(p + ".bak")
		if not parsed.is_empty():
			push_warning("Kayıt bozuk; yedekten geri yüklendi: " + p.get_file())
	return parsed


func mark_dirty() -> void:
	_dirty = true
	changed.emit()


func reset_progress() -> void:
	var keep_settings: Dictionary = data.settings.duplicate(true)
	data = default_data()
	data.settings = keep_settings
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
	count_stat("hints_used")
	hints_changed.emit(hints())
	return true


func count_stat(key: String, n: int = 1) -> void:
	data.stats[key] = int(data.stats.get(key, 0)) + n
	mark_dirty()


## Laboratuvar bu çocuk için ilk kez açıldı. Önceden keşfi olan eski kayıtta başlangıç bilinemez (-1).
func mark_first_open() -> void:
	if int(data.stats.get("first_open", 0)) != 0:
		return
	data.stats.first_open = int(Time.get_unix_time_from_system()) if data.discovered.is_empty() else -1
	mark_dirty()


const FIRST_MINUTES := 10

## Kapalı test ölçümleri (spec 12 hedefleri: ilk keşfe < 20 sn, ilk oturumda ≥ 8 keşif).
## first_discovery_sec: -1 = henüz keşif yok; known=false: başlangıç bilinmiyor.
static func test_metrics(d: Dictionary) -> Dictionary:
	var st: Dictionary = d.get("stats", {})
	var start := int(st.get("first_open", 0))
	var times: Array = []
	for id in d.get("discovery_log", {}):
		times.append(int(d.discovery_log[id]))
	times.sort()
	var first := -1
	var early := 0
	if start > 0:
		if not times.is_empty():
			first = maxi(0, times[0] - start)
		for t in times:
			if t - start <= FIRST_MINUTES * 60:
				early += 1
	var total_sec := 0
	for day in d.get("playtime", {}):
		total_sec += int(d.playtime[day])
	return {
		"known": start > 0,
		"first_discovery_sec": first,
		"first_minutes_count": early,
		"discoveries": times.size(),
		"mixes": int(st.get("mixes", 0)),
		"sneezes": int(st.get("sneezes", 0)),
		"hints_used": int(st.get("hints_used", 0)),
		"minutes": int(total_sec / 60.0),
	}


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


## Keşfedilmiş ama kitapta henüz açılmamış ("yeni") öğe sayısı.
func unseen_count(pack: String = "") -> int:
	var n := 0
	for id in data.discovered:
		if (pack == "" or GameData.pack_of(id) == pack) and not data.book_seen.has(id) and GameData.has_item(id):
			n += 1
	return n


func is_unseen(id: String) -> bool:
	return data.discovered.has(id) and not data.book_seen.has(id)


func mark_seen(id: String) -> void:
	if not data.book_seen.has(id):
		data.book_seen.append(id)
		mark_dirty()
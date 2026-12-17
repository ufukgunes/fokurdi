extends Node
## "Maymun" testi: gerçek Main sahnesinde rastgele dokunur, sürükler, basılı tutar ve geri tuşuna basar.
## Bir çocuğun beklenmedik dokunuş sıralarında çökme/tutarsızlık olmasın diye.
##   godot --headless --path . res://tests/MonkeyTest.tscn -- --seconds=60 --seed=7
##   --pack=<id>: o laboratuvarda başlar ve ekran atlarken yarı yarıya oraya döner (yeni paketi sınamak için; paket alınmış olmalı)
## Çıkış kodu 0 = hata yok. Her saniye yarım tutarlılık denetimi yapılır; betik hataları da sayılır.

class ErrorCounter extends Logger:
	var errors: Array[String] = []
	var _mutex := Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_mutex.lock()
		errors.append("%s:%d %s() %s %s" % [file, line, function, code, rationale])
		_mutex.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass


var main: Main
var _rng := RandomNumberGenerator.new()
var _log := ErrorCounter.new()
var _fails: Array[String] = []
var _actions := {}
var _screens := {}
var _max_step := {}  # profil -> görülen en yüksek öğretici adımı
var _fresh := false
var _focus_pack := ""


func _ready() -> void:
	var seconds := 45.0
	var seed_v := 1
	var fresh := false
	var lang := "tr"
	var owned := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seconds="):
			seconds = float(a.get_slice("=", 1))
		elif a.begins_with("--seed="):
			seed_v = int(a.get_slice("=", 1))
		elif a == "--fresh":
			fresh = true
			_fresh = true
		elif a.begins_with("--lang="):
			lang = a.get_slice("=", 1)
		elif a == "--owned":
			owned = true
		elif a.begins_with("--pack="):
			_focus_pack = a.get_slice("=", 1)
	_rng.seed = seed_v
	OS.add_logger(_log)
	SaveManager.use_test_storage("monkey_test")
	Settings.tracking_enabled = false
	SaveManager.data.settings.lang = lang
	Loc.set_language(lang)
	Store.mock_delay = 0.05
	if not fresh:
		# Öğretici bitmiş, birkaç keşfi olan bir çocuk: tüm ekranlar ve siparişler açık.
		SaveManager.set_tutorial_step(3)
		for id in ["steam", "cloud", "rain", "mud", "sprout", "lava", "stone", "sand", "glass"]:
			SaveManager.discover(id)
		SaveManager.add_stars(20)
		SaveManager.add_hints(3)
		_grant_paid_packs()
		# Başka içerik sürümünden kalan kimlikler: kayda yazılır, yeniden yüklenince kenara konmalı
		add_ghost_ids(SaveManager.data)
		SaveManager.save_now()
		SaveManager.load_game()
		if SaveManager.data.discovered.has("ghost_item") or not SaveManager.data.unknown_discovered.has("ghost_item"):
			_fails.append("bilinmeyen keşif yüklemede kenara konmadı")
		# İkinci çocuk: avatar düğmesi ve "Kim oynuyor?" seçicisi de denenir
		SaveManager.add_profile()
	# --fresh: ilk kez açan çocuk (öğretici başında, keşif yok)
	# --owned: paketleri alınmış (ya da deneme sürümündeki) çocuk; temeller Ev rafına ilk siparişten sonra gelir (karar #65)
	if owned:
		_grant_paid_packs()
	main = load("res://scenes/Main.tscn").instantiate()
	main.set_meta("skip_splash", true)
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(1.5).timeout
	if _focus_pack != "":
		if Main.can_enter_lab(_focus_pack):
			main.goto("lab", {"pack": _focus_pack})
			await get_tree().create_timer(0.6).timeout
		else:
			_fails.append("--pack=%s: laboratuvara girilemiyor (paket yok, yayında değil ya da alınmamış)" % _focus_pack)
	await _run(seconds)
	var final_step := SaveManager.tutorial_step()
	var final_found := SaveManager.discovered_count()
	print("profiller: %d, etkin: %s" % [SaveManager.profiles().size(), SaveManager.active_profile()])
	OS.remove_logger(_log)
	SaveManager.cleanup_test_storage()
	print("eylemler: ", _actions)
	print("ziyaret edilen ekranlar: ", _screens)
	for e in _log.errors.slice(0, 20):
		printerr("HATA: ", e)
	for f in _fails.slice(0, 20):
		printerr("TUTARSIZLIK: ", f)
	var ok := _log.errors.is_empty() and _fails.is_empty()
	print("==== maymun testi (tohum %d, %d sn%s, %s, öğretici adımı %d, %d keşif): %s ====" % [seed_v, int(seconds), (", yeni çocuk" if fresh else "") + (", paketli" if owned else "") + ((", " + _focus_pack + " laboratuvarı") if _focus_pack != "" else ""), lang, final_step, final_found,
		"BAŞARILI" if ok else "%d hata, %d tutarsızlık" % [_log.errors.size(), _fails.size()]])
	get_tree().quit(0 if ok else 1)


## Başka bir içerik sürümünden kalmış kayıt: artık var olmayan öğe/sipariş/şapka kimlikleri (çökmemeli).
static func add_ghost_ids(d: Dictionary) -> void:
	d.discovered.append("ghost_item")
	d.discovery_log["ghost_item"] = int(Time.get_unix_time_from_system())
	d.made_counts["ghost_item"] = 999
	d.hint_levels["ghost_item"] = 2
	d.book_seen.append("ghost_item")
	d.orders_done.append("o_ghost")
	d.active_order = "o_ghost"
	d.color_done.append("c_ghost")
	d.active_color_order = "c_ghost"
	d.wardrobe.owned.append("ghost_hat")
	d.wardrobe.equipped = "ghost_hat"
	d.badges.append("ghost_badge")


func _run(seconds: float) -> void:
	var t := 0.0
	var next_check := 0.5
	while t < seconds:
		var dt := await _random_action()
		t += dt
		if t >= next_check:
			next_check = t + 0.5
			_check_invariants()
		if not _fails.is_empty() and _fails.size() > 20:
			return


func _count(name: String) -> void:
	_actions[name] = int(_actions.get(name, 0)) + 1


func _random_action() -> float:
	var vp := get_viewport().get_visible_rect().size
	var p := Vector2(_rng.randf() * vp.x, _rng.randf() * vp.y)
	var r := _rng.randf()
	var start := Time.get_ticks_msec()
	if _rng.randf() < 0.6 and main.current is ColorScreen and not main.has_overlay():
		# Çocuk gibi: şişelere (bazen çok hızlı art arda) ve boşaltma düğmesine dokun.
		var cs := main.current as ColorScreen
		var n := cs._bottles.get_child_count()
		if n > 0:
			var b := cs._bottles.get_child(_rng.randi_range(0, n - 1)) as Control
			_count("şişeye dokun")
			for i in (1 if _rng.randf() < 0.7 else _rng.randi_range(2, 6)):
				if not is_instance_valid(b) or main.current != cs:
					break  # bir dokunuş ekranı değiştirdi (ör. çocuk yanlışlıkla geri düğmesine bastı)
				await _tap(b.get_global_rect().get_center())
			await _frames(_rng.randi_range(1, 25))
			_screens[_screen_name()] = int(_screens.get(_screen_name(), 0)) + 1
			return maxf((Time.get_ticks_msec() - start) / 1000.0, 0.016)
	if _rng.randf() < 0.45 and main.current is LabScreen and not main.has_overlay():
		# Çocuk gibi: raftaki bir öğeye dokun ya da kazana/müşteriye sürükle.
		var l := main.current as LabScreen
		var on_screen: Array[String] = []
		var shelf_rect := l.shelf.get_global_rect()
		for id in l.shelf._order:
			if shelf_rect.has_point(l.shelf.slot_global_center(id)):
				on_screen.append(id)
		if not on_screen.is_empty():
			var item: String = on_screen[_rng.randi_range(0, on_screen.size() - 1)]
			var from := l.shelf.slot_global_center(item)
			var k := _rng.randf()
			var avatar := l.find_child("AvatarButton", true, false) as Control
			if k < 0.04 and avatar and avatar.is_visible_in_tree():
				_count("avatara dokun")
				await _tap(avatar.get_global_rect().get_center())
				await get_tree().create_timer(0.5).timeout
			elif k < 0.5:
				_count("öğeye dokun")
				await _tap(from)
			elif k < 0.85:
				_count("öğeyi kazana sürükle")
				await _drag(from, l.fokurdi.mouth_global() + Vector2(_rng.randf_range(-40, 40), _rng.randf_range(-20, 40)), _rng.randi_range(4, 14))
			else:
				_count("öğeyi müşteriye sürükle")
				await _drag(from, l.customer.target_global(), _rng.randi_range(4, 14))
			await _frames(_rng.randi_range(1, 20))
			_screens[_screen_name()] = int(_screens.get(_screen_name(), 0)) + 1
			return maxf((Time.get_ticks_msec() - start) / 1000.0, 0.016)
	if r < 0.5:
		_count("dokun")
		await _tap(p)
		await _frames(_rng.randi_range(1, 12))
	elif r < 0.78:
		_count("sürükle")
		var q := Vector2(_rng.randf() * vp.x, _rng.randf() * vp.y)
		await _drag(p, q, _rng.randi_range(2, 14))
	elif r < 0.84:
		_count("çift dokun")
		await _tap(p)
		await _tap(p)
	elif r < 0.88:
		_count("basılı tut")
		_mouse_button(p, true)
		await get_tree().create_timer(_rng.randf_range(0.3, 2.4)).timeout
		_mouse_button(p, false)
		# _tap gibi bir kare bekle: bırakış ekran değiştirdiyse yeni ekran yerleşsin. Beklemeden sonraki eylem
		# henüz yerleşmemiş ekranın (0, 0)'daki düğmelerine bakıyordu (tohum 199: şişe sanılan yer geri düğmesiydi).
		await get_tree().process_frame
	elif r < 0.92:
		_count("geri")
		main._go_back()
		await _frames(3)
	elif r < 0.96 and not main.has_overlay() and not _fresh:
		# Rastgele dokunuşların az bulduğu ekranlara doğrudan gidilir (Ebeveyn Alanı: kilidi geçmiş ebeveyn gibi).
		var s: String = ["lab", "book", "map", "color", "wardrobe", "lab", "parent"][_rng.randi_range(0, 6)]
		_count("ekrana git")
		if s == "lab":
			# Girilebilen bütün laboratuvarlar (yeni yayına giren paketler kendiliğinden katılır)
			var labs := GameData.lab_packs().filter(func(lp: String) -> bool: return Main.can_enter_lab(lp))
			var pick: String = labs[_rng.randi_range(0, labs.size() - 1)] if not labs.is_empty() else "home"
			if _focus_pack != "" and _rng.randf() < 0.5:
				pick = _focus_pack
			main.goto("lab", {"pack": pick})
		else:
			main.goto(s)
		await get_tree().create_timer(0.3).timeout
	else:
		_count("bekle")
		await get_tree().create_timer(_rng.randf_range(0.2, 2.0)).timeout
	_screens[_screen_name()] = int(_screens.get(_screen_name(), 0)) + 1
	return maxf((Time.get_ticks_msec() - start) / 1000.0, 0.016)


## Ziyaret sayacı için ekran adı; laboratuvarlar paketiyle ayrı sayılır ("lab:ocean").
func _screen_name() -> String:
	if main.current is LabScreen:
		return "lab:" + (main.current as LabScreen).lab_pack
	return main.current_name


func _check_invariants() -> void:
	var where := "%s (%d pencere üstte)" % [main.current_name, main.overlay_layer.get_child_count()]
	if not is_instance_valid(main.current):
		_fails.append("geçerli ekran yok: " + where)
		return
	if SaveManager.stars() < 0:
		_fails.append("yıldız eksiye düştü: %d — %s" % [SaveManager.stars(), where])
	if SaveManager.hints() < 0:
		_fails.append("ipucu eksiye düştü: %d — %s" % [SaveManager.hints(), where])
	if main.overlay_layer.get_child_count() > 4:
		_fails.append("üst üste çok pencere: " + where)
	if main.current is ColorScreen:
		var cs := main.current as ColorScreen
		if ColorMixer.total(cs.drops) > ColorMixer.MAX_DROPS:
			_fails.append("renk kazanında %d damla — %s" % [ColorMixer.total(cs.drops), where])
	if main.current is LabScreen:
		var l := main.current as LabScreen
		if l.pending != "" and not SaveManager.is_known(l.pending) and not GameData.base_items(Store.owned_pack_ids()).has(l.pending):
			_fails.append("kazanda bilinmeyen öğe: %s — %s" % [l.pending, where])
		if not l.busy and not main.has_overlay():
			var want := l.available_items()
			var have: Array = l.shelf._all.duplicate()
			want.sort()
			have.sort()
			if want != have:
				_fails.append("raf laboratuvarla uyuşmuyor: rafta %s, olmalı %s — %s" % [have, want, where])
	var prof := SaveManager.active_profile()
	var best: int = _max_step.get(prof, 0)
	if SaveManager.tutorial_step() < best:
		_fails.append("öğretici geri gitti (%s): %d -> %d — %s" % [prof, best, SaveManager.tutorial_step(), where])
	_max_step[prof] = maxi(best, SaveManager.tutorial_step())
	if SaveManager.tutorial_step() == 0 and SaveManager.discovered_count() > 0 and not (main.current is LabScreen and (main.current as LabScreen).busy) and not main.has_overlay():
		_fails.append("keşif var ama öğretici adım 0'da kaldı (%d keşif)" % SaveManager.discovered_count())
	for key in ["discovered", "orders_done", "color_done", "badges"]:
		var arr: Array = SaveManager.data[key]
		var uniq := {}
		for x in arr:
			uniq[x] = true
		if uniq.size() != arr.size():
			_fails.append("kayıtta tekrarlanan %s: %s" % [key, arr])
	var hats: Array = SaveManager.data.wardrobe.owned
	var hat_set := {}
	for h in hats:
		hat_set[h] = true
	if hat_set.size() != hats.size():
		_fails.append("kayıtta tekrarlanan kostüm: %s" % [hats])
	for id in SaveManager.data.discovered:
		if not GameData.items.has(id):
			_fails.append("kayıtta bilinmeyen keşif: %s" % id)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _tap(pos: Vector2) -> void:
	_mouse_move(pos, Vector2.ZERO, false)
	await get_tree().process_frame
	_mouse_button(pos, true)
	await get_tree().process_frame
	_mouse_button(pos, false)
	await get_tree().process_frame


func _drag(from: Vector2, to: Vector2, steps: int) -> void:
	_mouse_move(from, Vector2.ZERO, false)
	await get_tree().process_frame
	_mouse_button(from, true)
	await get_tree().process_frame
	var prev := from
	for i in range(1, steps + 1):
		var p := from.lerp(to, float(i) / steps)
		_mouse_move(p, p - prev, true)
		prev = p
		await get_tree().process_frame
	_mouse_button(to, false)
	await get_tree().process_frame


func _mouse_button(pos: Vector2, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = pos
	ev.global_position = pos
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	get_viewport().push_input(ev, true)


func _mouse_move(pos: Vector2, rel: Vector2, held: bool) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = pos
	ev.global_position = pos
	ev.relative = rel
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	get_viewport().push_input(ev, true)


## Yayındaki bütün ücretli paketler (yeni paket gelince test kendiliğinden kapsar).
func _grant_paid_packs() -> void:
	for p in GameData.pack_ids:
		if GameData.packs[p].status == "paid":
			Store._grant(Store.product_for_pack(p))

extends Node
## "Maymun" testi: gerçek Main sahnesinde rastgele dokunur, sürükler, basılı tutar ve geri tuşuna basar.
## Bir çocuğun beklenmedik dokunuş sıralarında çökme/tutarsızlık olmasın diye.
##   godot --headless --path . res://tests/MonkeyTest.tscn -- --seconds=60 --seed=7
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


func _ready() -> void:
	var seconds := 45.0
	var seed_v := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seconds="):
			seconds = float(a.get_slice("=", 1))
		elif a.begins_with("--seed="):
			seed_v = int(a.get_slice("=", 1))
	_rng.seed = seed_v
	OS.add_logger(_log)
	SaveManager.use_test_storage("monkey_test")
	Settings.tracking_enabled = false
	SaveManager.data.settings.lang = "tr"
	Store.mock_delay = 0.05
	# Öğretici bitmiş, birkaç keşfi olan bir çocuk: tüm ekranlar ve siparişler açık.
	SaveManager.set_tutorial_step(3)
	for id in ["steam", "cloud", "rain", "mud", "sprout", "lava", "stone", "sand", "glass"]:
		SaveManager.discover(id)
	SaveManager.add_stars(20)
	SaveManager.add_hints(3)
	Store._grant("pack_space")
	main = load("res://scenes/Main.tscn").instantiate()
	main.set_meta("skip_splash", true)
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(1.5).timeout
	await _run(seconds)
	OS.remove_logger(_log)
	SaveManager.cleanup_test_storage()
	print("eylemler: ", _actions)
	print("ziyaret edilen ekranlar: ", _screens)
	for e in _log.errors.slice(0, 20):
		printerr("HATA: ", e)
	for f in _fails.slice(0, 20):
		printerr("TUTARSIZLIK: ", f)
	var ok := _log.errors.is_empty() and _fails.is_empty()
	print("==== maymun testi (tohum %d, %d sn): %s ====" % [seed_v, int(seconds),
		"BAŞARILI" if ok else "%d hata, %d tutarsızlık" % [_log.errors.size(), _fails.size()]])
	get_tree().quit(0 if ok else 1)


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
	elif r < 0.92:
		_count("geri")
		main._go_back()
		await _frames(3)
	elif r < 0.96 and not main.has_overlay():
		# Rastgele dokunuşların az bulduğu ekranlara doğrudan gidilir (çocuk düğmeyle de gidebilir).
		var s: String = ["lab", "book", "map", "color", "wardrobe", "lab"][_rng.randi_range(0, 5)]
		_count("ekrana git")
		if s == "lab":
			main.goto("lab", {"pack": ["home", "space"][_rng.randi_range(0, 1)]})
		else:
			main.goto(s)
		await get_tree().create_timer(0.3).timeout
	else:
		_count("bekle")
		await get_tree().create_timer(_rng.randf_range(0.2, 2.0)).timeout
	_screens[main.current_name] = int(_screens.get(main.current_name, 0)) + 1
	return maxf((Time.get_ticks_msec() - start) / 1000.0, 0.016)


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

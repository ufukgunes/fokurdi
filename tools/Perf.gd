extends Node
## Geliştirme aracı: tüm öğeler keşfedilmişken ekranların kurulum süresini ölçer.
##   godot --path . res://tools/Perf.tscn          (pencereli: gerçek çizim dahil)
##   godot --headless --path . res://tools/Perf.tscn (yalnız betik/düğüm maliyeti)
## Masaüstü sonuçları telefona doğrudan aktarılmaz; değişiklik öncesi/sonrası karşılaştırma içindir.

const SCREENS := [["lab", {"pack": "home"}], ["book", {"pack": "home"}], ["lab", {"pack": "space"}],
	["book", {"pack": "space"}], ["map", {}], ["color", {}], ["wardrobe", {}], ["parent", {}]]


func _ready() -> void:
	SaveManager.use_test_storage("perf")
	Settings.tracking_enabled = false
	SaveManager.device.owned_packs_cache = ["pack_all"]
	for p in GameData.lab_packs():
		for id in GameData.discoverable_in_pack(p):
			SaveManager.discover(id)
	SaveManager.data.tutorial = 3
	var main: Main = load("res://scenes/Main.tscn").instantiate()
	main.set_meta("skip_splash", true)
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(1.0).timeout
	print("Düğüm sayısı (başlangıç): ", get_tree().get_node_count())
	var best := {}
	var worst_frame := {}
	for round in 5:
		for s in SCREENS:
			var t0 := Time.get_ticks_usec()
			main.goto(s[0], s[1])
			await get_tree().process_frame
			var build_ms := (Time.get_ticks_usec() - t0) / 1000.0
			# Sonraki birkaç karenin en uzunu (ilk düzen + çizim)
			var worst := 0.0
			for i in 10:
				var f0 := Time.get_ticks_usec()
				await get_tree().process_frame
				worst = maxf(worst, (Time.get_ticks_usec() - f0) / 1000.0)
			var key: String = s[0] + " " + String(s[1].get("pack", ""))
			if round == 0:
				print("%-14s İLK açılış %6.1f ms   sonraki en uzun kare %5.1f ms" % [key, build_ms, worst])
			if round > 0:
				best[key] = minf(best.get(key, 1e9), build_ms)
				worst_frame[key] = maxf(worst_frame.get(key, 0.0), worst)
			await get_tree().create_timer(0.3).timeout
	for key in best:
		print("%-14s kurulum (en iyi) %6.1f ms   sonraki en uzun kare %5.1f ms" % [key, best[key], worst_frame[key]])
	await _micro(main)
	SaveManager.cleanup_test_storage()
	get_tree().quit()


## Parça maliyetleri: 100 adet oluşturup ağaca ekleme + ilk kare.
func _micro(main: Main) -> void:
	main.goto("map")
	await get_tree().create_timer(0.3).timeout
	var ids := GameData.discoverable_in_pack("home").slice(0, 60) + GameData.discoverable_in_pack("space").slice(0, 40)
	var cases := {
		"ItemIcon x100": func(box: Control): for id in ids: box.add_child(ItemIcon.make(id, 104)),
		"Label x100": func(box: Control): for id in ids: box.add_child(UI.label(Loc.item_name(id), 20)),
		"fit_label x100": func(box: Control):
			for id in ids:
				var l := UI.label(Loc.item_name(id), 20)
				UI.fit_label(l, 122, 2, 15)
				box.add_child(l),
		"Button x100": func(box: Control): for id in ids: box.add_child(UI.text_button("x", 20)),
		"emoji Label x100": func(box: Control): for id in ids: box.add_child(UI.emoji_label(GameData.icon(id), 58)),
		"emoji+SysFont x100": func(box: Control):
			var sf := SystemFont.new()
			sf.font_names = PackedStringArray(["Noto Color Emoji", "Apple Color Emoji", "Segoe UI Emoji"])
			for id in ids:
				var l := UI.emoji_label(GameData.icon(id), 58)
				l.add_theme_font_override("font", sf)
				box.add_child(l),
		"draw_string x100": func(box: Control):
			for id in ids:
				var c := _Glyph.new()
				c.text = GameData.icon(id)
				c.custom_minimum_size = Vector2(104, 104)
				box.add_child(c),
		"ItemIcon noBG x100": func(box: Control):
			for id in ids:
				var ic := ItemIcon.make(id, 104)
				ic.show_bg = false
				box.add_child(ic),
	}
	for name in cases:
		var best := 1e9
		for rep in 3:
			var box := GridContainer.new()
			box.columns = 10
			main.add_child(box)
			var t0 := Time.get_ticks_usec()
			cases[name].call(box)
			await get_tree().process_frame
			best = minf(best, (Time.get_ticks_usec() - t0) / 1000.0)
			box.queue_free()
			await get_tree().process_frame
		print("%-16s %6.1f ms" % [name, best])


class _Glyph extends Control:
	var text := ""
	func _draw() -> void:
		var f := get_theme_default_font()
		var fs := int(size.x * 0.56)
		var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		draw_string(f, Vector2((size.x - w.x) / 2.0, (size.y + f.get_ascent(fs) - f.get_descent(fs)) / 2.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)

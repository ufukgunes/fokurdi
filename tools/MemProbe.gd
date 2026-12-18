extends Node
## Geliştirme aracı: ekranlar arasında gezerken belleği ve yazı tipi önbelleklerini yazar (karar #77).
##   godot --headless --path . res://tools/MemProbe.tscn -- [--size=2560x1600] [--no-warmer] [--all]
## --size: pencere boyu (varsayılan tablet, 2560x1600). Ekran büyütmesi buna göre değişir, yazı tipleri
##         büyütülmüş puntoda ayrıca önbelleğe girebilir (satırda "punto@büyütme").
## --no-warmer: açılıştaki emoji ısıtıcısını kapatır. --all: bütün laboratuvarlar satın alınmış sayılır.
## Her satır: Godot'nun kendi belleği (static) ve yazı tiplerinin önbellekleri; altında her yazı tipinin
## dolu önbellekleri (punto: öğe sayısı, doku sayısı, boyut). Telefondaki PSS'nin yerini tutmaz:
## değişiklik öncesi/sonrası karşılaştırma içindir (telefonda: adb shell dumpsys meminfo com.guneslabs.fokurdi).

const ROUTE := ["book", "lab", "parent", "map", "wardrobe", "color", "lab", "book", "lab"]
const WAIT := 2.5


func _ready() -> void:
	SaveManager.use_test_storage("mem_probe")
	Settings.tracking_enabled = false
	var args := OS.get_cmdline_user_args()
	var size := Vector2i(2560, 1600)
	for a in args:
		if a.begins_with("--size="):
			var p := a.trim_prefix("--size=").split("x")
			size = Vector2i(int(p[0]), int(p[1]))
	if "--all" in args:
		SaveManager.device.owned_packs_cache = ["pack_all"]
	get_window().size = size
	var main: Main = load("res://scenes/Main.tscn").instantiate()
	main.set_meta("skip_splash", true)
	get_tree().root.add_child.call_deferred(main)
	await get_tree().process_frame
	if "--no-warmer" in args and is_instance_valid(main.emoji_warmer):
		main.emoji_warmer.free()
	print("Bellek ölçümü: %dx%d, ısıtıcı %s, %s" % [size.x, size.y, "kapalı" if "--no-warmer" in args else "açık",
		"bütün laboratuvarlar" if "--all" in args else "yalnız ücretsizler"])
	await get_tree().create_timer(WAIT).timeout
	report("lab")
	for s in ROUTE:
		main.goto(s)
		await get_tree().create_timer(WAIT).timeout
		report(s)
	SaveManager.cleanup_test_storage()
	get_tree().quit()


func report(tag: String) -> void:
	var ts := TextServerManager.get_primary_interface()
	var lines := PackedStringArray()
	var all_fonts := 0
	for f: Font in [UI.emoji_font(), ThemeDB.fallback_font]:
		if f == null:
			continue
		var total := 0
		var caches := PackedStringArray()
		for rid in f.get_rids():
			for info in ts.font_get_size_cache_info(rid):
				var bytes := int(info.get("textures_size", 0))
				if bytes == 0:
					continue
				total += bytes
				var px: Vector2i = info.get("size_px", Vector2i.ZERO)
				var over := float(info.get("viewport_oversampling", 0.0))
				caches.append("%d%s: %d/%d/%.1f MB" % [px.x, "@%.1f" % over if over > 0.0 else "",
					int(info.get("glyphs", 0)), int(info.get("textures", 0)), bytes / 1048576.0])
		all_fonts += total
		var font_name := f.resource_path.get_file() if f.resource_path != "" else "metin yazı tipi"
		lines.append("%s %.1f MB [%s]" % [font_name, total / 1048576.0, ", ".join(caches)])
	print("== %-8s static %.1f MB, yazı tipleri %.1f MB, düğüm %d" % [tag,
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, all_fonts / 1048576.0,
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	for l in lines:
		print("     ", l)

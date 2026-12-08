extends Node
## Uçtan uca akış testi: gerçek Main sahnesini geçici kayıtla çalıştırır ve oyunu otomatik oynar.
##   godot --headless --path . res://tests/FlowTest.tscn

var _fails := 0
var main: Main


func _ready() -> void:
	SaveManager.autosave = false
	Settings.tracking_enabled = false
	SaveManager.path = "user://flow_test_save.json"
	SaveManager.data = SaveManager.default_data()
	SaveManager.data.settings.lang = "tr"
	Store.mock_delay = 0.05
	main = load("res://scenes/Main.tscn").instantiate()
	main.set_meta("skip_splash", true)
	get_tree().root.add_child.call_deferred(main)
	await wait(1.5)
	await run()
	DirAccess.remove_absolute(SaveManager.path)
	print("==== akış testi: %s ====" % ("BAŞARILI" if _fails == 0 else "%d HATA" % _fails))
	get_tree().quit(1 if _fails > 0 else 0)


func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func check(cond: bool, msg: String) -> void:
	if not cond:
		_fails += 1
		printerr("FAIL: ", msg)
	else:
		print("  ok: ", msg)


func lab() -> LabScreen:
	return main.current as LabScreen


## Üstteki pencereleri kapatır (keşif kartı vb.).
func close_overlays() -> void:
	for c in main.overlay_layer.get_children():
		if c.has_method("close"):
			c.call("close")
	await wait(0.3)


func mix(a: String, b: String) -> void:
	lab()._add_to_pot(a)
	await wait(0.1)
	lab()._add_to_pot(b)
	# karıştırma + keşif kartı açılana kadar bekle
	var t := 0.0
	while t < 4.0 and lab().busy and not main.has_overlay():
		await wait(0.1)
		t += 0.1
	if main.has_overlay():
		await wait(0.2)
		await close_overlays()
	t = 0.0
	while t < 4.0 and lab().busy:
		await wait(0.1)
		t += 0.1


func run() -> void:
	check(main.current_name == "lab", "laboratuvar açıldı")
	check(SaveManager.tutorial_step() == 0, "öğretici adım 0")
	check(lab().shelf.has_item("water") and lab().shelf.has_item("fire"), "rafta temel malzemeler")

	await mix("water", "fire")
	check(SaveManager.is_known("steam"), "su + ateş -> buhar keşfedildi")
	check(lab().shelf.has_item("steam"), "buhar rafa eklendi")
	check(SaveManager.tutorial_step() == 1, "öğretici adım 1")

	await mix("water", "air")
	check(not SaveManager.is_known("air|water"), "tarifsiz karışım: hapşırık (çökme yok)")
	check(not lab().busy and lab().pending == "", "hapşırıktan sonra kazan boş")

	await mix("steam", "air")
	check(SaveManager.is_known("cloud"), "buhar + hava -> bulut")
	check(SaveManager.tutorial_step() == 2, "öğretici adım 2 (siparişler açıldı)")
	await wait(2.5)
	check(lab().customer.has_order(), "ilk müşteri geldi")
	check(lab().customer.wants() == "rain", "ilk sipariş: yağmur")

	var stars_before := SaveManager.stars()
	var hints_before := SaveManager.hints()
	await mix("cloud", "water")
	await wait(1.5)
	check(SaveManager.is_known("rain"), "bulut + su -> yağmur")
	check(SaveManager.data.orders_done.has("o_rabbit_rain"), "yağmur siparişi otomatik teslim edildi")
	check(SaveManager.stars() == stars_before + 1, "yıldız kazanıldı")
	check(SaveManager.hints() == hints_before + 1, "ipucu hakkı kazanıldı")

	await mix("water", "fire")
	check(SaveManager.data.made_counts.get("steam", 0) == 2, "bilinen tarif tekrar yapılabilir")

	# Kilitli tarif -> "Büyüğünü çağır"
	SaveManager.discover("sand")
	SaveManager.discover("glass")
	SaveManager.discover("sun")
	SaveManager.discover("star")
	lab()._refresh_shelf()
	lab()._add_to_pot("glass")
	await wait(0.1)
	lab()._add_to_pot("star")
	await wait(3.0)
	var has_card := false
	for c in main.overlay_layer.get_children():
		if c is CallAdultCard:
			has_card = true
	check(has_card, "kilitli teleskop -> büyüğünü çağır kartı")
	check(not SaveManager.is_known("telescope"), "kilitli öğe keşfedilmedi")
	await close_overlays()
	await wait(0.5)

	# Satın alma (mock) -> teleskop açılır
	Store.purchase("pack_space")
	await wait(0.4)
	check(Store.is_pack_owned("space"), "mock satın alma uzay paketini açtı")
	check(SaveManager.owns_hat("hat_ufo"), "paket kostümü açıldı")
	await mix("glass", "star")
	check(SaveManager.is_known("telescope"), "satın almadan sonra teleskop keşfedildi")

	# Diğer ekranlar açılıp kapanabiliyor mu?
	for s in ["book", "map", "color", "wardrobe", "parent", "lab"]:
		main.goto(s)
		await wait(0.6)
		check(main.current_name == s and is_instance_valid(main.current), "ekran açıldı: " + s)

	# Renk kazanı: turuncu siparişi
	main.goto("color")
	await wait(1.0)
	var cs := main.current as ColorScreen
	check(cs.order.get("id", "") == "c_orange", "ilk renk siparişi turuncu")
	var bottle: Control = cs._bottles.get_child(0)
	await cs._add_drop("R", bottle)
	await cs._add_drop("Y", bottle)
	await wait(0.3)
	check(SaveManager.data.color_done.has("c_orange"), "kırmızı + sarı = turuncu siparişi tamam")

	# Süre sınırı -> uyku
	Settings.set_time_limit(15)
	SaveManager.data.playtime[Settings.today()] = 16 * 60.0
	Settings.check_time_limit()
	await wait(0.3)
	var sleeping := false
	for c in main.overlay_layer.get_children():
		if c is SleepOverlay:
			sleeping = true
	check(sleeping, "süre dolunca Fokurdi uyudu")

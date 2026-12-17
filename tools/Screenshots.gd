extends Node
## Geliştirme aracı: ekranları sırayla açıp ekran görüntüsü alır (görsel kontrol için).
##   godot --path . res://tools/Screenshots.tscn -- --out=C:/yol/klasor [--lang=en] [--size=1024x768]
## Kayıt dosyasına dokunmaz: geçici kayıt kullanır.

var out_dir := "user://screens"
var lang := "tr"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		if a.begins_with("--lang="):
			lang = a.substr(7)
		if a.begins_with("--size="):
			# Tablet (4:3) / uzun telefon (20:9) düzeni için: --size=1024x768, --size=1600x720
			var wh := a.substr(7).split("x")
			get_window().size = Vector2i(int(wh[0]), int(wh[1]))
	DirAccess.make_dir_recursive_absolute(out_dir)
	SaveManager.use_test_storage("screenshots")
	Settings.tracking_enabled = false
	SaveManager.data.settings.lang = lang
	# Windows metin okuma sesi (yalnız İngilizce sesler kurulu) büyük pencerede oyunu kilitleyebiliyor; görüntüye sesi gerekmez
	SaveManager.data.settings.device_voice = false
	Loc.lang = lang
	# Örnek ilerleme
	for id in ["steam", "mud", "lava", "smoke", "lake", "sea", "sun", "wind", "cloud", "rain", "rainbow",
			"sprout", "flower", "tree", "stone", "sand", "glass", "star", "lightning", "life", "bird", "fish"]:
		SaveManager.discover(id)
	SaveManager.data.tutorial = 3
	# Örnek 7 günlük veri (rapor grafiği için)
	var now := int(Time.get_unix_time_from_system())
	var k := 0
	for id in SaveManager.data.discovered:
		SaveManager.data.discovery_log[id] = now - ([0, 1, 1, 3, 4, 4, 4, 6][k % 8]) * 86400
		k += 1
	var ws := WeekChart.week_series({}, {}, "tr", now)
	var mins := [12, 25, 0, 18, 30, 9, 22]
	for i in 7:
		SaveManager.data.playtime[ws.keys[i]] = mins[i] * 60.0
	SaveManager.data.stars = 12
	SaveManager.data.hint_levels = {"cold": 2}
	SaveManager.give_hat("hat_top")
	SaveManager.equip_hat("hat_top")
	var main: Main = load("res://scenes/Main.tscn").instantiate()
	main.set_meta("skip_splash", true)
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(3.5).timeout
	await _shot("01_lab")
	# Sol çentik benzetimi (güvenli alan): arayüz içeri çekilmeli, arka plan tam ekran kalmalı
	main.screen_layer.offset_left = 70
	await get_tree().create_timer(0.5).timeout
	await _shot("01b_lab_notch")
	main.screen_layer.offset_left = 0
	await get_tree().create_timer(0.3).timeout
	var lab: LabScreen = main.current
	lab._add_to_pot("water")
	await get_tree().create_timer(0.5).timeout
	await _shot("02_lab_pending")
	main.show_discovery("rainbow")
	await get_tree().create_timer(1.0).timeout
	await _shot("03_discovery")
	main.overlay_layer.get_child(0).queue_free()
	main.goto("book")
	await get_tree().create_timer(0.8).timeout
	await _shot("04_book")
	var card := HintCard.new()
	card.item_id = "cold"
	card.level = 2
	main.add_overlay(card)
	await get_tree().create_timer(0.6).timeout
	await _shot("05_hint")
	card.queue_free()
	main.goto("map")
	await get_tree().create_timer(0.6).timeout
	await _shot("06_map")
	main.show_call_adult("space")
	await get_tree().create_timer(0.8).timeout
	await _shot("07_call_adult")
	for c in main.overlay_layer.get_children():
		c.queue_free()
	main.goto("color")
	await get_tree().create_timer(1.2).timeout
	var cs: ColorScreen = main.current
	cs.drops = {"R": 1, "Y": 0, "B": 1, "W": 0, "K": 0}
	cs._fok.set_liquid(ColorMixer.mix(cs.drops))
	cs._redraw_dots()
	cs._fok.talk(3.0)
	await get_tree().create_timer(0.6).timeout
	await _shot("08_color")
	main.goto("wardrobe")
	await get_tree().create_timer(0.6).timeout
	await _shot("09_wardrobe")
	main.open_parent_gate(func(): pass)
	await get_tree().create_timer(0.6).timeout
	await _shot("10_parent_gate")
	for c in main.overlay_layer.get_children():
		c.queue_free()
	SaveManager.add_profile()
	main.goto("parent")
	await get_tree().create_timer(0.6).timeout
	await _shot("11_parent_zone")
	var pk := ProfilePicker.new()
	pk.main = main
	main.add_overlay(pk)
	await get_tree().create_timer(0.6).timeout
	await _shot("11c_profile_picker")
	pk.queue_free()
	var pz: ParentZoneScreen = main.current
	var eb := pz.find_child("exp_rainbow_glass", true, false) as Button
	if eb:
		eb.pressed.emit()
		await get_tree().create_timer(0.4).timeout
		# "Evde Deneyin" bölümü ekranın tepesinden başlar. Yalnız görünür kılmak açık deneyi alta yaslıyordu;
		# geniş, alçak ekranlarda (telefon, Play) üstte yarım kesik bir grafik şeridi kalıyordu.
		# Açık deneyin metni sığmazsa yine görünür kılınır.
		var sec := eb.get_parent().get_parent() as Control
		pz._scroll.scroll_vertical = int(sec.position.y)
		await get_tree().process_frame
		pz._scroll.ensure_control_visible(eb.get_parent().get_child(eb.get_index() + 1))
		await get_tree().create_timer(0.3).timeout
		await _shot("11d_experiments")
	pz._scroll.ensure_control_visible(pz._packs_section)
	await get_tree().create_timer(0.4).timeout
	await _shot("11b_parent_packs")
	# Geliştirici görüntüsü (mağazaya değil): Ebeveyn Alanı'nın en altındaki deneme ölçümleri (karar #59)
	var first_t := now
	for id in SaveManager.data.discovery_log:
		first_t = mini(first_t, int(SaveManager.data.discovery_log[id]))
	SaveManager.data.stats = {"first_open": first_t - 14, "mixes": 41, "sneezes": 15, "hints_used": 2}
	main.goto("parent")
	await get_tree().create_timer(0.6).timeout
	var pz2: ParentZoneScreen = main.current
	pz2._scroll.scroll_vertical = 100000
	await get_tree().create_timer(0.4).timeout
	await _shot("x_dev_test_metrics")
	# Geliştirici görüntüsü: açık kaynak lisansları (Godot, emoji yazı tipi, Play Billing)
	var lic_btn := pz2.find_child("licenses_btn", true, false) as Button
	if lic_btn:
		lic_btn.pressed.emit()
		await get_tree().create_timer(0.5).timeout
		await _shot("x_licenses")
	# Uzay paketi satın alınmış gibi: rafta 🌌 Uzay temel öğesi de olsun
	SaveManager.device.owned_packs_cache = ["pack_space"]
	main.goto("lab", {"pack": "space"})
	await get_tree().create_timer(1.0).timeout
	await _shot("12_space_lab")
	# İki tarifli öğenin bilgi kartı (Uzay + Cam ya da Yıldız + ... = Teleskop)
	SaveManager.discover("telescope")
	main.show_info("telescope")
	await get_tree().create_timer(0.8).timeout
	await _shot("12a_two_recipes")
	for c in main.overlay_layer.get_children():
		c.queue_free()
	# En kalabalık hâli: iki dilli ad da açık
	SaveManager.data.settings.bilingual = true
	main.show_info("comet")
	await get_tree().create_timer(0.8).timeout
	await _shot("12a2_two_recipes_bilingual")
	SaveManager.data.settings.bilingual = false
	for c in main.overlay_layer.get_children():
		c.queue_free()
	GameData.include_unreleased = true
	GameData.load_all(GameData.DATA_DIR)
	SaveManager.device.owned_packs_cache = ["pack_all"]
	SaveManager.discover("trex")
	SaveManager.discover("sauropod")
	main.goto("lab", {"pack": "dino"})
	await get_tree().create_timer(1.0).timeout
	await _shot("12b_dino_lab")
	for id in GameData.discoverable_in_pack("dino"):
		SaveManager.discover(id)
	main.goto("book", {"pack": "dino"})
	await get_tree().create_timer(0.8).timeout
	await _shot("12c_dino_book")
	var book: BookScreen = main.current
	book._scroll.scroll_vertical = 100000
	await get_tree().create_timer(0.3).timeout
	await _shot("12d_dino_book_end")
	# Okyanus (karar #66): laboratuvar, kitap ve bilgi kartı. 12e_ocean_lab mağaza görüntülerinde 6. sırada.
	if GameData.packs.has("ocean"):
		for id in ["octopus", "dolphin", "coral", "anchor", "ship"]:
			SaveManager.discover(id)
		main.goto("lab", {"pack": "ocean"})
		await get_tree().create_timer(1.0).timeout
		await _shot("12e_ocean_lab")
		for id in GameData.discoverable_in_pack("ocean"):
			SaveManager.discover(id)
		main.goto("book", {"pack": "ocean"})
		await get_tree().create_timer(0.8).timeout
		await _shot("12f_ocean_book")
		main.show_info("salt")
		await get_tree().create_timer(0.8).timeout
		await _shot("12g_ocean_info")
		for c in main.overlay_layer.get_children():
			c.queue_free()
	# Tatlı Mutfağı (karar #70): laboratuvar, kitap ve bilgi kartı
	if GameData.packs.has("bakery"):
		for id in ["ice_cream", "strawberry", "caramel", "cookie", "cupcake"]:
			SaveManager.discover(id)
		main.goto("lab", {"pack": "bakery"})
		await get_tree().create_timer(1.0).timeout
		await _shot("12h_bakery_lab")
		for id in GameData.discoverable_in_pack("bakery"):
			SaveManager.discover(id)
		main.goto("book", {"pack": "bakery"})
		await get_tree().create_timer(0.8).timeout
		await _shot("12i_bakery_book")
		main.show_info("popcorn")
		await get_tree().create_timer(0.8).timeout
		await _shot("12j_bakery_info")
		for c in main.overlay_layer.get_children():
			c.queue_free()
	# Kış Laboratuvarı (karar #70): laboratuvar, kitap ve bilgi kartı
	if GameData.packs.has("winter"):
		for id in ["penguin", "sled", "polar_bear", "wool", "skis"]:
			SaveManager.discover(id)
		main.goto("lab", {"pack": "winter"})
		await get_tree().create_timer(1.0).timeout
		await _shot("12k_winter_lab")
		for id in GameData.discoverable_in_pack("winter"):
			SaveManager.discover(id)
		main.goto("book", {"pack": "winter"})
		await get_tree().create_timer(0.8).timeout
		await _shot("12l_winter_book")
		main.show_info("breath_cloud")
		await get_tree().create_timer(0.8).timeout
		await _shot("12m_winter_info")
		for c in main.overlay_layer.get_children():
			c.queue_free()
	# Sihirli Orman (karar #70): laboratuvar, kitap ve bilgi kartı
	if GameData.packs.has("forest"):
		for id in ["mushroom", "caterpillar", "fairy", "unicorn", "potion"]:
			SaveManager.discover(id)
		main.goto("lab", {"pack": "forest"})
		await get_tree().create_timer(1.0).timeout
		await _shot("12n_forest_lab")
		for id in GameData.discoverable_in_pack("forest"):
			SaveManager.discover(id)
		main.goto("book", {"pack": "forest"})
		await get_tree().create_timer(0.8).timeout
		await _shot("12o_forest_book")
		main.show_info("fairy_chimney")
		await get_tree().create_timer(0.8).timeout
		await _shot("12p_forest_info")
		for c in main.overlay_layer.get_children():
			c.queue_free()
	Settings.set_time_limit(15)
	SaveManager.data.playtime[Settings.today()] = 16 * 60.0
	main._on_time_up()
	await get_tree().create_timer(1.0).timeout
	await _shot("13_sleep")
	SaveManager.cleanup_test_storage()
	print("Ekran görüntüleri: ", ProjectSettings.globalize_path(out_dir))
	get_tree().quit()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))

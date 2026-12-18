extends Node
## Uçtan uca akış testi: gerçek Main sahnesini geçici kayıtla çalıştırır ve oyunu otomatik oynar.
##   godot --headless --path . res://tests/FlowTest.tscn

var _fails := 0
var main: Main


func _ready() -> void:
	SaveManager.use_test_storage("flow_test")
	Settings.tracking_enabled = false
	SaveManager.data.settings.lang = "tr"
	Store.mock_delay = 0.05
	main = load("res://scenes/Main.tscn").instantiate()
	main.set_meta("skip_splash", true)
	get_tree().root.add_child.call_deferred(main)
	await wait(1.5)
	await run()
	SaveManager.cleanup_test_storage()
	print("==== akış testi: %s ====" % ("BAŞARILI" if _fails == 0 else "%d HATA" % _fails))
	get_tree().quit(1 if _fails > 0 else 0)


func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


## Kaydırma kabının içinde dokunmayı tutan (parmakla kaydırmayı engelleyen) denetimler; bilerek tutanlar hariç
## (UI.keeps_touch: kaydırıcı, metin kutusu, basılı tutmalı düğmeler).
func touch_blockers(n: Node) -> Array[String]:
	var out: Array[String] = []
	for c in n.get_children():
		if UI.keeps_touch(c):
			continue
		if c is Control and (c as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
			out.append("%s (%s)" % [c.name, c.get_class()])
		out.append_array(touch_blockers(c))
	return out


## Yük altında (yavaş makine) sabit beklemeler yetmeyebilir: koşul sağlanana kadar en çok `limit` sn bekle.
func wait_until(cond: Callable, limit: float = 5.0) -> bool:
	var t := 0.0
	while not cond.call() and t < limit:
		await get_tree().process_frame
		t += get_process_delta_time()
	return cond.call()


func check(cond: bool, msg: String) -> void:
	if not cond:
		_fails += 1
		printerr("FAIL: ", msg)
	else:
		print("  ok: ", msg)


func lab() -> LabScreen:
	return main.current as LabScreen


## Ev laboratuvarında malzemeleri rafta olan, sonucu henüz bilinmeyen bir Ev tarifi: [a, b, sonuç] (yoksa boş).
func unknown_home_pair() -> Array:
	var avail := lab().available_items()
	for r in GameData.recipes.values():
		if GameData.pack_of(r.result) == "home" and not SaveManager.is_known(r.result) and avail.has(r.a) and avail.has(r.b):
			return [r.a, r.b, r.result]
	return []


## Izgaradaki bütün kartlar ekranın içinde ve `avoid` ile çakışmıyor mu (ölçek hesaba katılır)?
func grid_fits(grid: GridContainer, avoid: Control = null) -> bool:
	var vp := grid.get_viewport_rect()
	for c in grid.get_children():
		if c.is_queued_for_deletion():
			continue
		var r := (c as Control).get_global_rect()
		if not vp.encloses(r) or (avoid != null and r.intersects(avoid.get_global_rect())):
			return false
	return true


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


func drag(from: Vector2, to: Vector2) -> void:
	_mouse_move(from, Vector2.ZERO, false)
	await get_tree().process_frame
	_mouse_button(from, true)
	await get_tree().process_frame
	var steps := 12
	var prev := from
	for i in range(1, steps + 1):
		var p := from.lerp(to, float(i) / steps)
		_mouse_move(p, p - prev, true)
		prev = p
		await get_tree().process_frame
	_mouse_button(to, false)
	await get_tree().process_frame


## Parmak sürüklemesi (fare öykünmesi olmadan): dokunma -> ScreenDrag adımları -> kaldırma.
func screen_drag(from: Vector2, to: Vector2) -> void:
	var down := InputEventScreenTouch.new()
	down.position = from
	down.pressed = true
	get_viewport().push_input(down, true)
	await get_tree().process_frame
	var prev := from
	for i in range(1, 9):
		var p := from.lerp(to, i / 8.0)
		var d := InputEventScreenDrag.new()
		d.position = p
		d.relative = p - prev
		prev = p
		get_viewport().push_input(d, true)
		await get_tree().process_frame
	var up := InputEventScreenTouch.new()
	up.position = to
	get_viewport().push_input(up, true)
	await get_tree().process_frame


func tap(pos: Vector2) -> void:
	_mouse_move(pos, Vector2.ZERO, false)
	await get_tree().process_frame
	_mouse_button(pos, true)
	await get_tree().process_frame
	_mouse_button(pos, false)
	await get_tree().process_frame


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
	var m := SaveManager.test_metrics(SaveManager.data)
	check(m.known and m.first_discovery_sec >= 0 and m.mixes >= 2 and m.sneezes >= 1,
		"deneme ölçümleri sayıldı: ilk keşif %d sn, karışım %d, hapşırık %d" % [m.first_discovery_sec, m.mixes, m.sneezes])
	check(not lab().busy and lab().pending == "", "hapşırıktan sonra kazan boş")
	# Takılma yardımı: iki kez acıkınca bir malzeme parlatılır
	lab()._hungry_count = 1
	lab()._idle = LabScreen.IDLE_HUNGRY_SEC + 0.1
	await wait(0.2)
	check(lab()._nudged.size() == 1, "takılan çocuğa bir malzeme gösterildi: %s" % [lab()._nudged])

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

	# Beklemeden art arda hapşıran (aktif ama takılan) çocuk da yardım alır
	lab()._clear_nudge()
	lab()._hungry_count = 0
	lab()._fail_streak = 0
	var known: Array = lab().available_items()
	var bad_pairs: Array = []
	for i in known.size():
		for j in range(i, known.size()):
			if bad_pairs.size() < LabScreen.FAIL_NUDGE and RecipeResolver.resolve(known[i], known[j], GameData.recipes, GameData.items, Store.owned_pack_ids()).status == RecipeResolver.Status.NONE:
				bad_pairs.append([known[i], known[j]])
	for p in bad_pairs:
		lab()._idle = 0.0
		await mix(p[0], p[1])
	check(lab()._fail_streak == LabScreen.FAIL_NUDGE, "art arda hapşırıklar sayıldı (%d)" % lab()._fail_streak)
	check(lab()._nudged.size() >= 1, "art arda %d hapşırıktan sonra malzeme gösterildi" % LabScreen.FAIL_NUDGE)
	lab()._clear_nudge()
	lab()._fail_streak = 0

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
	# İkinci kilitli deneme: tam ekran kart yine açılmaz (ısrarcı satış yok), balon + ses yeter
	Audio.said_log.clear()
	lab()._add_to_pot("glass")
	await wait(0.1)
	lab()._add_to_pot("star")
	await wait(3.0)
	var card_again := false
	for c in main.overlay_layer.get_children():
		if c is CallAdultCard:
			card_again = true
	check(not card_again, "aynı paketin ikinci kilitli tarifinde kart tekrar açılmaz")
	check(Audio.said_log.has("ui.locked_elsewhere"), "kilitli tarif seslendirilir")
	check(not lab().busy, "kilitli tariften sonra kazan yeniden kullanılabilir")
	await close_overlays()

	# Satın alma (mock) -> teleskop açılır; yeni laboratuvarın emojileri arka planda önbelleğe alınır (karar #77)
	var warm_jobs: Array = []
	var on_bought := func(_id): warm_jobs.append(main.emoji_warmer.remaining() if is_instance_valid(main.emoji_warmer) else 0)
	Store.purchase_completed.connect(on_bought)
	Store.purchase("pack_space")
	await wait(0.4)
	Store.purchase_completed.disconnect(on_bought)
	check(Store.is_pack_owned("space"), "mock satın alma uzay paketini açtı")
	var space_jobs := EmojiWarmer.build_jobs(EmojiWarmer.owned_item_ids()).size()
	check(warm_jobs == [space_jobs] and space_jobs > EmojiWarmer.build_jobs(GameData.items_in_pack("home")).size(),
			"satın almadan sonra uzay emojileri de ısıtılır (%s / %d)" % [warm_jobs, space_jobs])
	check(SaveManager.owns_hat("hat_ufo"), "paket kostümü açıldı")
	await mix("glass", "star")
	check(SaveManager.is_known("telescope"), "satın almadan sonra teleskop keşfedildi")
	# En kalabalık bilgi kartı (iki tarif + iki dilli ad + üç satırlık İngilizce bilgi) ekrana sığar
	# (başsız pencere kare açılıyor; bu kontrol için telefon oranı)
	var win_before := get_window().size
	get_window().size = Vector2i(1280, 720)
	await wait(0.1)
	var lang_before := Loc.lang
	Loc.lang = "en"
	SaveManager.data.settings.bilingual = true
	main.show_info("comet")
	await wait(0.6)
	var info_card: DiscoveryPopup = null
	for c in main.overlay_layer.get_children():
		if c is DiscoveryPopup:
			info_card = c
	var card_h := info_card.panel.get_combined_minimum_size().y if info_card else 9999.0
	var view_h := main.get_viewport_rect().size.y
	check(view_h == 720.0 and card_h <= view_h, "iki tarifli bilgi kartı ekrana sığar (%d / %d px)" % [card_h, view_h])
	SaveManager.data.settings.bilingual = false
	Loc.lang = lang_before
	await close_overlays()
	get_window().size = win_before
	await wait(0.1)

	# Diğer ekranlar açılıp kapanabiliyor mu?
	for s in ["book", "map", "color", "wardrobe", "parent", "lab"]:
		main.goto(s)
		await wait(0.6)
		check(main.current_name == s and is_instance_valid(main.current), "ekran açıldı: " + s)
		if s == "map" or s == "book":
			# oda dekoru (raflar/pencere) kartların ve sekmelerin arasından görünmesin
			check(main.background.theme_name == ("map" if s == "map" else "plain"), "dekorsuz arka plan: " + s)

	# Renk kazanı: turuncu siparişi
	main.goto("color")
	await wait(1.0)
	var cs := main.current as ColorScreen
	check(cs.order.get("id", "") == "c_orange", "ilk renk siparişi turuncu")
	check(cs._hand != null and cs._hand.visible and cs._next_needed_drop() == "R", "ilk girişte el kırmızı şişeyi gösteriyor")
	var bottle: Control = cs._bottles.get_child(0)
	await cs._add_drop("R", bottle)
	await cs._add_drop("Y", bottle)
	await wait(0.3)
	check(SaveManager.data.color_done.has("c_orange"), "kırmızı + sarı = turuncu siparişi tamam")
	check(not cs._hand.visible and SaveManager.data.badges.has("color_tutorial"), "başarıdan sonra el gizlendi, öğretici bitti")
	# Hızlı dokunuş: damlalar havadayken sipariş tamamlanırsa geç düşenler ikinci kez ödüllendirmez
	await wait(2.8)
	cs.order = GameData.color_order("c_orange")
	for k in cs.drops:
		cs.drops[k] = 0
	var color_stars := SaveManager.stars()
	for k in ["R", "Y", "R", "Y"]:
		cs._add_drop(k, bottle)
		await wait(0.05)
	await wait(0.6)
	check(SaveManager.stars() == color_stars + 1, "hızlı damlalar siparişi bir kez ödüllendirdi (%d -> %d)" % [color_stars, SaveManager.stars()])
	await wait(2.8)
	for k in cs.drops:
		cs.drops[k] = 0
	for i in 14:
		cs._add_drop("B", bottle)
	await wait(0.6)
	check(ColorMixer.total(cs.drops) <= ColorMixer.MAX_DROPS, "havadaki damlalar da sınıra sayılır (%d)" % ColorMixer.total(cs.drops))
	# Kitapta yeni işareti
	check(SaveManager.unseen_count() > 0, "keşifler kitapta 'yeni' sayılır")
	SaveManager.mark_seen("steam")
	check(not SaveManager.is_unseen("steam"), "açılan öğe artık yeni değil")

	# Gerçek girdi olaylarıyla raf hareketleri
	main.goto("lab")
	await wait(1.0)
	var l := lab()
	var water_pos := l.shelf.slot_global_center("water")
	var mouth := l.fokurdi.mouth_global()
	await drag(water_pos, mouth + Vector2(0, 20))
	await wait(0.3)
	check(l.pending == "water", "raftan kazana sürükle-bırak çalışıyor")
	# Yüzen ikonun tam üstüne bırakmak da çalışmalı
	var fire_pos := l.shelf.slot_global_center("fire")
	await drag(fire_pos, l._pending_icon.get_global_rect().get_center())
	var t2 := 0.0
	while t2 < 4.0 and (l.busy or main.has_overlay()):
		if main.has_overlay():
			await close_overlays()
		await wait(0.1)
		t2 += 0.1
	check(SaveManager.data.made_counts.get("steam", 0) >= 3, "yüzen ikonun üstüne bırakınca da karışım oldu")
	# Kısa dokunuş = kazana at
	await tap(l.shelf.slot_global_center("air"))
	await wait(0.8)
	check(l.pending == "air", "kısa dokunuş öğeyi kazana attı")
	check(l.pending == "air", "(ön koşul) kazanda hava yüzüyor")
	await tap(l._pending_icon.get_global_rect().get_center())
	await wait(0.2)
	check(l.pending == "", "yüzen öğeye dokununca geri döndü")
	# Neredeyse yatay (hafif eğik) hareket de kaydırmadır
	var b2 := l.shelf._scroll
	var mid := l.shelf.get_global_rect().get_center()
	await drag(mid, mid + Vector2(-300, -40))
	await wait(0.3)
	check(l.pending == "" and l.shelf._scroll != b2, "hafif eğik yatay hareket kaydırma sayıldı")
	# Yatay kaydırma sürükleme başlatmamalı
	var before := l.shelf._scroll
	await drag(mid + Vector2(-200, 0), mid + Vector2(100, 0))
	await wait(0.3)
	check(l.pending == "" and not get_viewport().gui_is_dragging(), "yatay hareket sürükleme başlatmadı")
	check(l.shelf._scroll != before or l.shelf._max_scroll() == 0.0, "yatay hareket rafı kaydırdı")

	# Raf kategori filtresi
	var tabs: GridContainer = l.get_node("ShelfTabs")
	check(l.available_items().size() >= LabScreen.TABS_MIN_ITEMS or not tabs.visible, "raf kısayken kategori düğmeleri gizli")
	for id in ["mud", "lava", "lake", "sea", "wind", "sprout", "flower", "tree", "stone", "metal"]:
		SaveManager.discover(id)
	l._refresh_shelf()
	await wait(0.2)
	check(tabs.visible and tabs.get_child_count() > 2, "raf uzayınca kategori düğmeleri görünür")
	l.shelf.set_filter("weather")
	var only_weather := true
	for id in l.shelf._order:
		if GameData.item(id).category != "weather":
			only_weather = false
	check(only_weather and l.shelf._order.size() > 0, "filtre yalnız hava olaylarını gösterir")
	await wait(0.1)
	var tabs_y_before: float = tabs.position.y
	l.shelf.set_filter("")
	check(tabs.get_child_count() == l.shelf.categories().size() + 1, "eski kategori düğmeleri hemen ızgaradan çıkarıldı (%d)" % tabs.get_child_count())
	await wait(0.1)
	check(absf(tabs.position.y - tabs_y_before) < 1.0 and tabs.position.y > 120.0, "kategoriye dokununca düğmeler yerinde kalır (y=%d)" % tabs.position.y)
	l.shelf.set_filter("weather")
	l.shelf.highlight("water", true)
	check(l.shelf.filter == "" and l.shelf._order.has("water"), "gizli öğe parlatılınca filtre kalkar")
	l.shelf.highlight("water", false)

	# Raftan müşteriye sürükleyerek teslim
	var waited := 0.0
	while not l.customer.has_order() and waited < 6.0:
		await wait(0.2)
		waited += 0.2
	if l.customer.has_order():
		var want := l.customer.wants()
		if not SaveManager.is_known(want):
			SaveManager.discover(want)
			l._refresh_shelf()
			await wait(0.1)
		l.shelf.scroll_to_item(want)
		await wait(0.6)
		var done_before: int = SaveManager.data.orders_done.size()
		var stars0 := SaveManager.stars()
		var hints0 := SaveManager.hints()
		var o_stars := int(l.customer.order.stars)
		await drag(l.shelf.slot_global_center(want), l.customer.target_global())
		# Öğe müşteriye uçarken aynı öğe tekrar bırakılırsa ikinci ödül yok
		l._try_deliver(want, l.customer.target_global())
		await wait(1.0)
		check(SaveManager.stars() > stars0, "raftan müşteriye sürükleyerek teslim (%s)" % want)
		check(SaveManager.stars() == stars0 + o_stars and SaveManager.hints() == hints0 + 1, "uçuş sırasında ikinci bırakış ikinci kez ödüllendirmedi (yıldız %d -> %d, ipucu %d -> %d)" % [stars0, SaveManager.stars(), hints0, SaveManager.hints()])
		check(SaveManager.data.orders_done.size() >= done_before, "sipariş kaydı tutarlı")
	else:
		check(false, "teslim testi için müşteri gelmedi")

	# Ebeveyn kilidi: basılı tut -> yanlış cevap -> doğru cevap -> Ebeveyn Alanı
	main.goto("lab")
	await wait(0.8)
	var parent_btn: Button = null
	for b in lab().get_node("TopRight").get_children():
		if b is Button and b.text == "🔒":
			parent_btn = b
	await tap(parent_btn.get_global_rect().get_center())
	await wait(0.5)
	var gate: ParentGate = null
	for c in main.overlay_layer.get_children():
		if c is ParentGate:
			gate = c
	check(gate != null, "kilit butonu ebeveyn kilidini açtı")
	if gate:
		var hold_center := gate._hold_btn.get_global_rect().get_center()
		_mouse_move(hold_center, Vector2.ZERO, false)
		await get_tree().process_frame
		_mouse_button(hold_center, true)
		await wait(1.0)
		_mouse_button(hold_center, false)
		await wait(0.1)
		check(not gate._pad.visible, "1 sn basılı tutmak yetmez")
		_mouse_button(hold_center, true)
		await wait(2.3)
		_mouse_button(hold_center, false)
		await wait(0.1)
		check(gate._pad.visible, "2 sn basılı tutunca soru geldi")
		check(not gate._question.text.contains(str(gate._a)) or gate._a > 9, "soru rakamla değil yazıyla")
		gate._on_digit(0)
		gate._check()
		await wait(0.2)
		check(is_instance_valid(gate) and gate._pad.visible and main.current_name == "lab", "yanlış cevap kilidi açmadı")
		var ans := str(gate._a + gate._b)
		for ch in ans:
			gate._on_digit(int(ch))
		gate._check()
		await wait(0.6)
		check(main.current_name == "parent", "doğru cevap Ebeveyn Alanı'nı açtı")
		# Evde Deneyin: renk deneyi hep açık; dokununca ayrıntı açılır
		var pz0 := main.current as ParentZoneScreen
		var eb := pz0.find_child("exp_colors", true, false) as Button
		check(eb != null, "Evde Deneyin bölümünde renk deneyi var")
		if eb:
			pz0._scroll.ensure_control_visible(eb)
			await wait(0.3)
			await tap(eb.get_global_rect().get_center())
			await wait(0.3)
			var body := eb.get_parent().get_child(eb.get_index() + 1) as Control
			check(body.visible, "deney kartına dokununca ayrıntı açıldı")
		check(pz0.find_child("exp_moon_diary", true, false) == null, "keşfedilmemiş öğenin deneyi kilitli")

	# Satın alma mesajları (sahte mağaza): vazgeçince sessiz, mağazaya ulaşılamazsa yol gösterici;
	# başarıda ekran yeniden kurulur ve teşekkür yeni ekranda görünür (eskiden eski ekranla birlikte kayboluyordu)
	Store.debug_clear_purchases()
	main.goto("parent")
	await wait(0.6)
	var pzs := main.current as ParentZoneScreen
	var mock := Store.impl as MockBackend
	mock.fail_next = "cancelled"
	pzs._buy("pack_dino", "dino")
	await wait(0.9)
	check(pzs._status.text == "", "vazgeçilen satın almada hata yazısı yok")
	mock.fail_next = "not_connected"
	pzs._buy("pack_dino", "dino")
	await wait(0.9)
	check(pzs._status.text == Loc.t("ui.store_offline"), "mağazaya ulaşılamayınca yol gösterici mesaj")
	check(pzs._status.get_global_rect().end.x <= pzs.get_viewport_rect().size.x + 1, \
		"uzun durum mesajı ekrana sığar (%d px)" % pzs._status.get_global_rect().end.x)
	mock.fail_next = "app_store_error"
	pzs._buy("pack_dino", "dino")
	await wait(0.9)
	check(pzs._status.text == Loc.t("ui.purchase_fail_ios") \
		and pzs._status.get_global_rect().end.x <= pzs.get_viewport_rect().size.x + 1, \
		"iOS satın alma hatası mesajı ekrana sığar (%d px)" % pzs._status.get_global_rect().end.x)
	pzs._buy("pack_dino", "dino")
	await wait(1.2)
	var pz1 := main.current as ParentZoneScreen
	check(pz1 != null and pz1 != pzs and Store.is_pack_owned("dino") and pz1._status.text.contains(Loc.t("pack.dino")), \
		"başarılı satın almada teşekkür yeni ekranda görünür")

	# iOS eklentisi yanıtı StoreKit'in iş parçacığından yayar: ertelenmiş bağlantı işleyiciyi ana iş parçacığına taşır
	var ios_fake = load("res://tests/FakeIOSInAppPurchase.gd").new()
	var ios := AppStoreBackend.new()
	ios.store = ios_fake
	add_child(ios)
	ios.start(PackedStringArray(["pack_space"]))
	var ios_got: Array = []
	ios.purchased.connect(func(id): ios_got.append([id, OS.get_thread_caller_id() == OS.get_main_thread_id()]))
	var th := Thread.new()
	th.start(func(): ios_fake.response.emit("purchase", {"request": "purchase", "result": "success", "productID": "pack_space"}))
	th.wait_to_finish()
	check(ios_got.is_empty(), "iş parçacığından gelen yanıt orada işlenmez")
	await get_tree().process_frame
	check(ios_got == [["pack_space", true]], "iOS yanıtı ana iş parçacığında işlenir (%s)" % [ios_got])
	ios.queue_free()

	# Ev Laboratuvarı'nı bitirme -> taç + yeni yer önerisi (büyüğünü çağır kartı)
	Store.debug_clear_purchases()
	for id in GameData.discoverable_in_pack("home"):
		if id != "bread":
			SaveManager.discover(id)
	main.goto("lab")
	await wait(1.0)
	lab().customer.order = {}
	lab()._add_to_pot("wheat")
	await wait(0.1)
	lab()._add_to_pot("fire")
	var card_seen := false
	var tw := 0.0
	while tw < 14.0 and not card_seen:
		for c in main.overlay_layer.get_children():
			if c is DiscoveryPopup:
				c.close()
			elif c is CallAdultCard:
				card_seen = true
		await wait(0.2)
		tw += 0.2
	check(SaveManager.owns_hat("hat_crown"), "Ev Laboratuvarı bitince taç verildi")
	check(card_seen, "bitişte yeni yer önerisi (büyüğünü çağır kartı) gösterildi")
	await close_overlays()

	# Çocuk profilleri: Ebeveyn Alanı'ndan ekle -> Lab'da avatar -> seçiciden geç
	main.goto("parent")
	await wait(0.6)
	var pz := main.current as ParentZoneScreen
	# Parmakla kaydırma: kartlar ve düğmeler dokunmayı tutarsa telefonda sayfa yalnız kaydırma çubuğundan kayar
	# (masaüstünde Godot dokunma sürüklemesini işlemediği için davranış değil bu değişmez denetlenir)
	var pz_block := touch_blockers(pz._list)
	check(pz_block.is_empty(), "Ebeveyn Alanı parmakla kayar: içerikte dokunmayı tutan yok %s" % [pz_block])
	check(pz._reset_btn.mouse_filter == Control.MOUSE_FILTER_STOP, "sıfırlama düğmesi dokunmayı tutar (basılı tutma kaydırmayla bölünmez)")
	# Açık kaynak lisansları: düğme metni ilk dokunuşta kurup açar, ikincide kapatır
	var lic_btn := pz.find_child("licenses_btn", true, false) as Button
	check(lic_btn != null, "Ebeveyn Alanı'nda lisans düğmesi var")
	if lic_btn:
		pz._scroll.ensure_control_visible(lic_btn)
		await wait(0.3)
		await tap(lic_btn.get_global_rect().get_center())
		await wait(0.4)
		var lic := pz.find_child("licenses_text", true, false) as TextEdit
		check(lic != null and lic.visible and not lic.editable and lic.text.contains("The FreeType Project"),
				"lisans metni açıldı, salt okunur")
		if lic:
			pz._scroll.ensure_control_visible(lic)
			await wait(0.3)
			var lic_mid := lic.get_global_rect().get_center()
			var lic_v0 := lic.scroll_vertical
			await screen_drag(lic_mid + Vector2(0, 150), lic_mid - Vector2(0, 150))
			check(lic.scroll_vertical > lic_v0 + 3.0 and not lic.has_selection(),
					"lisans metni parmakla kayar, seçilmez (%.1f satır)" % (lic.scroll_vertical - lic_v0))
		pz._scroll.ensure_control_visible(lic_btn)
		await wait(0.3)
		await tap(lic_btn.get_global_rect().get_center())
		await wait(0.3)
		check(lic != null and not lic.visible, "lisans metni kapandı")
	pz._add_profile()
	await wait(0.6)
	check(SaveManager.profiles().size() == 2, "Ebeveyn Alanı'ndan profil eklendi")
	main.goto("lab")
	await wait(0.8)
	var av_btn: Button = lab().get_node("TopLeft/AvatarButton")
	check(av_btn != null and av_btn.text == SaveManager.avatar(), "birden çok profilde avatar butonu görünür")
	await tap(av_btn.get_global_rect().get_center())
	await wait(0.6)
	var picker: ProfilePicker = null
	for c in main.overlay_layer.get_children():
		if c is ProfilePicker:
			picker = c
	check(picker != null, "avatar butonu 'Kim oynuyor?' seçicisini açtı")
	if picker:
		picker._pick("p2")
		await wait(1.0)
		check(SaveManager.active_profile() == "p2", "seçiciyle profil değişti")
		check(main.current_name == "lab" and lab().available_items().size() == 4, "yeni çocuğun rafında yalnız temel malzemeler")
		check(SaveManager.tutorial_step() == 0, "yeni çocuk öğreticiden başlar")
		# Eli izlemeyen çocuk: ilk keşfi buhar değil çamur olsa da öğretici ilerler
		await mix("water", "earth")
		check(SaveManager.is_known("mud") and SaveManager.tutorial_step() == 1, "ilk keşif buhar olmasa da öğretici ilerledi (adım %d)" % SaveManager.tutorial_step())
		check(not lab()._hand.visible, "öğretici eli gizlendi")
	SaveManager.switch_profile("p1")
	main.goto("lab")
	await wait(0.6)

	# Dinozor paketi (yayında; include_unreleased burada etkisiz ama zararsız)
	GameData.include_unreleased = true
	GameData.load_all(GameData.DATA_DIR)
	SaveManager.device.owned_packs_cache = ["pack_all"]
	check(GameData.lab_packs().has("dino"), "dinozor laboratuvar listesinde")
	main.goto("lab", {"pack": "dino"})
	await wait(0.8)
	check(main.background.theme_name == "dino", "dinozor arka planı")
	check(lab().available_items().has("fossil") and lab().available_items()[0] == "fossil", "rafta önce fosil")
	check(lab()._nudged.size() == 2 and lab()._nudged[0] == "fossil", "ilk girişte tanıtım: fosil ve onunla karışan malzeme parlıyor %s" % [lab()._nudged])
	var bub: SpeechBubble = lab().bubble
	check(bub.visible and bub.position.x + bub.size.x <= lab().fokurdi.face_left_x() + 0.5,
		"tanıtım balonu Fokurdi'nin yüzünü kapatmaz (sağ kenar %d, yüz %d)" % [bub.position.x + bub.size.x, lab().fokurdi.face_left_x()])
	var tabs_c: Control = lab().get_node("ShelfTabs")
	check(tabs_c.visible and bub.position.x >= tabs_c.position.x + tabs_c.size.x,
		"tanıtım balonu kategori düğmelerini örtmez (balon %d, düğmeler %d)" % [bub.position.x, tabs_c.position.x + tabs_c.size.x])
	check(SaveManager.data.badges.has("lab_intro_dino"), "tanıtım bir kez gösterildi olarak kaydedildi")
	await mix("life", "volcano")
	check(SaveManager.is_known("trex"), "dinozor laboratuvarında T-Rex keşfedildi")
	var shelf_order: Array = lab().shelf._order
	check(shelf_order.find("trex") == 1 and shelf_order.find("trex") < shelf_order.find("water"),
		"yeni dinozor öğesi rafta fosilin yanına girdi (Ev öğelerinin arkasına değil)")
	check(shelf_order == lab().available_items(), "raf sırası laboratuvar sırasıyla aynı")
	main.goto("book", {"pack": "dino"})
	await wait(0.6)
	check((main.current as BookScreen).pack == "dino", "kitapta dinozor sayfası")
	var all_cells := func() -> bool: return (main.current as BookScreen)._grid.get_child_count() == GameData.items_in_pack("dino").size()
	check(await wait_until(all_cells), "kitabın tüm hücreleri kademeli kuruldu")
	var book_block := touch_blockers((main.current as BookScreen)._scroll)
	check(book_block.is_empty(), "kitap hücrelerin üstünden de parmakla kayar %s" % [book_block.slice(0, 3)])
	# Üst satır ekrana sığar: paket düğmeleri çoğalınca (öneriler yayına girince 7 laboratuvar) başlık küçülür
	var book := main.current as BookScreen
	var vw := book.get_viewport_rect().size.x
	check(book._hints.get_global_rect().end.x <= vw + 0.5, "kitabın üst satırı ekrana sığar (%d laboratuvar, sağ kenar %d / %d)" % [GameData.lab_packs().size(), book._hints.get_global_rect().end.x, vw])
	book._counter.text = "Çok Ama Çok Uzun Bir Laboratuvar Adı  45 / 45"
	book._fit_counter()
	await wait(0.2)
	check(book._hints.get_global_rect().end.x <= vw + 0.5 and book._counter.get_theme_font_size("font_size") < BookScreen.COUNTER_FONT,
		"uzun başlık küçülür, satır yine sığar (punto %d)" % book._counter.get_theme_font_size("font_size"))
	book._refresh_header()
	# Android geri tuşu: uygulama kapanmaz, son laboratuvara (Dinozor) döner
	check(not get_tree().quit_on_go_back, "geri tuşu uygulamayı kapatmaz")
	main._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait(0.6)
	check(main.current_name == "lab" and lab().lab_pack == "dino", "geri tuşu kitaptan Dinozor laboratuvarına döndü")
	main.goto("wardrobe")
	await wait(0.4)
	main._go_back()
	await wait(0.6)
	check(lab().lab_pack == "dino", "gardıroptan geri: aynı laboratuvar")
	check(lab()._nudged.is_empty() and lab().pack_intro_pair().is_empty(), "tanıtım ikinci girişte tekrarlanmaz")
	# Paketler geldikçe şapkalar ve kapılar çoğalır: dolap ve harita ızgarası ekrana sığar (gerekirse küçülür).
	# Başsız pencere kare açılır; en dar yükseklik telefon oranıdır
	var win_was := get_window().size
	get_window().size = Vector2i(1280, 720)
	await wait(0.1)
	main.goto("wardrobe")
	await wait(0.6)
	check(main.get_viewport_rect().size == Vector2(1280, 720), "(ön koşul) telefon oranı 1280×720")
	var wr := main.current as WardrobeScreen
	# Görünen şapka sayısı veriden az olabilir: "yakında" paketin (taslak dalı) şapkası gösterilmez
	var hats_shown := wr._grid.get_child_count()
	# Yedi laboratuvarla 13 şapka: dört sütun biraz küçülür (karar #69), kartlar yine büyük dokunma hedefi
	check(grid_fits(wr._grid, wr._stars) and wr._grid.scale.x * WardrobeScreen.CARD.x >= UI.MIN_TOUCH,
		"dolap bugünkü %d şapkayla sığar, yıldız sayacına değmez (%d sütun, ölçek %.2f)" % [hats_shown, wr._grid.columns, wr._grid.scale.x])
	var hats_saved := GameData.wardrobe.duplicate()
	for i in 6:
		GameData.wardrobe.append({"id": "test_hat_%d" % i, "icon": "🎩", "cost": 3, "pack": ""})
	main.goto("wardrobe")
	await wait(0.6)
	wr = main.current as WardrobeScreen
	check(wr._grid.get_child_count() == hats_shown + 6 and grid_fits(wr._grid, wr._stars) and wr._grid.scale.x * WardrobeScreen.CARD.x >= UI.MIN_TOUCH,
		"%d şapkalı dolap da sığar, yıldız sayacına değmez (%d sütun, ölçek %.2f)" % [wr._grid.get_child_count(), wr._grid.columns, wr._grid.scale.x])
	GameData.wardrobe = hats_saved
	main.goto("map")
	await wait(0.6)
	var mp := main.current as MapScreen
	check(grid_fits(mp._grid) and is_equal_approx(mp._grid.scale.x, 1.0), "harita bugünkü %d kapıyla küçülmeden sığar" % mp._grid.get_child_count())
	var packs_saved := GameData.pack_ids.duplicate()
	GameData.pack_ids.append_array(["home", "color", "home", "color"])
	main.goto("map")
	await wait(0.6)
	mp = main.current as MapScreen
	check(mp._grid.get_child_count() == packs_saved.size() + 4 and grid_fits(mp._grid),
		"%d kapılı harita da sığar (%d sütun, ölçek %.2f)" % [mp._grid.get_child_count(), mp._grid.columns, mp._grid.scale.x])
	GameData.pack_ids = packs_saved
	get_window().size = win_was
	await wait(0.1)
	# Karışım animasyonu, çocuğun başka ekrana geçtiği karede biterse (maymun testi, tohum 107) sonuç işlenmez.
	# İşlenseydi keşif kartsız yazılırdı ve aynı karede kurulan yeni laboratuvarın rafında görünmezdi.
	# (Bu profil Ev tariflerini bitirdi; denetim öğreticiyi geçmiş yeni bir çocukta yapılır.)
	var mixer_kid := SaveManager.add_profile()
	SaveManager.switch_profile(mixer_kid)
	SaveManager.set_tutorial_step(3)
	main.goto("lab", {"pack": "home"})
	await wait(0.6)
	var mix_pair := unknown_home_pair()
	check(not mix_pair.is_empty(), "(ön koşul) malzemeleri rafta, sonucu bilinmeyen bir Ev tarifi var")
	if not mix_pair.is_empty():
		var old_lab := lab()
		old_lab._add_to_pot(mix_pair[0])
		await wait(0.1)
		old_lab._add_to_pot(mix_pair[1])
		main.goto("lab", {"pack": "home"})
		old_lab.fokurdi.state_finished.emit(Fokurdi.State.MIXING)
		await wait(1.0)
		check(not SaveManager.is_known(mix_pair[2]) and not lab().shelf.has_item(mix_pair[2]),
			"karışım bitmeden ekran değişince %s kartsız keşfedilmez, raf kayıtla uyumlu" % mix_pair[2])
	SaveManager.switch_profile("p1")
	SaveManager.delete_profile(mixer_kid)
	# Renk kazanında da: siparişi tamamlayan son damla, çocuğun başka ekrana geçtiği karede kazana düşerse sayılmaz
	# (kapanan ekran kayda yazmaz; yoksa yıldız ve sipariş, çocuğun görmediği bir kutlamayla verilirdi).
	main.goto("color")
	await wait(1.0)
	var old_cs := main.current as ColorScreen
	var c_stars := SaveManager.stars()
	var c_done: Array = SaveManager.data.color_done.duplicate()
	var c_last := ""
	for k in old_cs.drops:
		old_cs.drops[k] = int(old_cs.order.get("drops", {}).get(k, 0))
		if int(old_cs.drops[k]) > 0:
			c_last = k
	check(c_last != "" and not old_cs._busy, "(ön koşul) açık bir renk siparişi var")
	if c_last != "":
		old_cs.drops[c_last] = int(old_cs.drops[c_last]) - 1
		old_cs._add_drop(c_last, old_cs._bottles.get_child(0))
		main.goto("map")
		for t in get_tree().get_processed_tweens():
			t.custom_step(1.0)  # damla aynı karede kazana düşer
		await wait(0.5)
		check(SaveManager.stars() == c_stars and SaveManager.data.color_done == c_done,
			"renk ekranı kapanırken düşen son damla siparişi ödüllendirmez (%d -> %d yıldız)" % [c_stars, SaveManager.stars()])
	# Okyanus Laboratuvarı (karar #66): kendi arka planı, rafta önce Deniz Altı, paket tarifi çalışır
	check(GameData.lab_packs().has("ocean"), "okyanus laboratuvar listesinde")
	main.goto("lab", {"pack": "ocean"})
	await wait(0.8)
	check(main.background.theme_name == "ocean", "okyanus arka planı")
	check(lab().available_items()[0] == "underwater", "rafta önce deniz altı")
	await mix("underwater", "stone")
	check(SaveManager.is_known("coral"), "okyanus laboratuvarında mercan keşfedildi")
	# Tatlı Mutfağı, Kış ve Sihirli Orman (karar #70): kendi arka planı, rafta önce paketin temeli, paket tarifi çalışır
	for t in [["bakery", "sugar", "fire", "caramel"], ["winter", "winter", "fire", "candle"], ["forest", "magic", "water", "wishing_well"]]:
		check(GameData.lab_packs().has(t[0]), "%s laboratuvar listesinde" % t[0])
		main.goto("lab", {"pack": t[0]})
		await wait(0.8)
		check(main.background.theme_name == t[0], "%s arka planı" % t[0])
		check(lab().available_items()[0] == t[1], "%s rafında önce %s" % [t[0], t[1]])
		await mix(t[1], t[2])
		check(SaveManager.is_known(t[3]), "%s laboratuvarında %s keşfedildi" % [t[0], t[3]])
	main.goto("lab", {"pack": "dino"})
	await wait(0.6)
	# Karar #65: paketleri olan yeni çocuk Ev'de öğreticiye yalnız dört elementle başlar;
	# paket temelleri ilk sipariş teslim edilince rafa gelir. Paket laboratuvarında hep vardır.
	var kid := SaveManager.add_profile()
	SaveManager.switch_profile(kid)
	main.goto("lab", {"pack": "home"})
	await wait(0.6)
	check(lab().lab_pack == "home" and lab().available_items().size() == 4 and not lab().shelf.has_item("fossil"),
		"paketleri olan yeni çocuğun Ev rafında yalnız dört element %s" % [lab().available_items()])
	SaveManager.set_tutorial_step(3)
	lab()._reveal_pack_bases()
	check(lab().shelf.has_item("fossil") and lab().shelf.has_item("space"), "ilk siparişten sonra paket temelleri Ev rafına geldi")
	check(lab().shelf._order == lab().available_items(), "eklenen temeller raf sırasına uyuyor")
	SaveManager.set_tutorial_step(0)
	main.goto("lab", {"pack": "dino"})
	await wait(0.6)
	check(lab().available_items().has("fossil"), "Dinozor laboratuvarında yeni çocuk da fosili görür")
	SaveManager.switch_profile("p1")
	SaveManager.delete_profile(kid)
	main.goto("lab", {"pack": "dino"})
	await wait(0.6)
	GameData.include_unreleased = false
	GameData.load_all(GameData.DATA_DIR)
	SaveManager.device.owned_packs_cache = []
	main.goto("lab")
	await wait(0.6)
	check(lab().lab_pack == "home", "artık açık olmayan laboratuvar yerine Ev'e dönülür")
	# Kitapta satın alınmamış Uzay sayfasından geri: kilitli Uzay laboratuvarı değil, gelinen Ev
	main.goto("book", {"pack": "space"})
	await wait(0.6)
	check((main.current as BookScreen).pack == "space", "(ön koşul) kitapta alınmamış Uzay sayfası")
	(main.current.find_child("Back", true, false) as Button).pressed.emit()
	await wait(0.6)
	check(main.current_name == "lab" and lab().lab_pack == "home", "kitaptan geri: alınmamış pakete değil, gelinen laboratuvara")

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
	SaveManager.data.last_login_day = "2000-01-01"
	var sleep_hints := SaveManager.hints()
	# Ertesi gün: bugünün süresi sıfır (sınır yerinde); Fokurdi ebeveyn kilidi olmadan uyanır
	SaveManager.data.playtime[Settings.today()] = 0.0
	await wait(1.5)
	var still := false
	for c in main.overlay_layer.get_children():
		if c is SleepOverlay and not c.is_queued_for_deletion():
			still = true
	check(not still and not main.has_overlay(), "süre artık dolu değilken Fokurdi kendiliğinden uyandı")
	check(SaveManager.hints() == sleep_hints + 1 and SaveManager.data.last_login_day == Settings.today(), "uyanınca yeni günün ipucu hediyesi verildi (%d -> %d)" % [sleep_hints, SaveManager.hints()])
	# Uygulama arka plandan dönünce de (laboratuvar açıkken) yeni günün hediyesi verilir, bir kez
	SaveManager.data.last_login_day = "2000-01-01"
	lab().notification(NOTIFICATION_APPLICATION_RESUMED)
	lab().notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(SaveManager.hints() == sleep_hints + 2, "arka plandan dönüşte günün hediyesi bir kez verildi (%d)" % SaveManager.hints())

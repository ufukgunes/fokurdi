extends Node
## Başsız test koşucusu:
##   godot --headless --path . res://tests/TestRunner.tscn
## Çıkış kodu 0 = tüm testler geçti.

var _fails := 0
var _passes := 0
var _current := ""


func _ready() -> void:
	SaveManager.use_test_storage("unit_test")
	Settings.tracking_enabled = false
	var tests := [
		"test_content_valid",
		"test_resolver_order_independent",
		"test_resolver_none_and_self",
		"test_resolver_locked_and_trial",
		"test_pack_all_unlocks_everything",
		"test_reachable_steps",
		"test_order_first_is_rain",
		"test_orders_always_doable",
		"test_orders_respect_threshold",
		"test_hint_levels",
		"test_color_mixer_basics",
		"test_color_orders_self_match",
		"test_save_migrate",
		"test_unknown_ids_set_aside",
		"test_save_roundtrip",
		"test_number_words",
		"test_home_lab_size",
		"test_suggest_pair",
		"test_save_backup_recovery",
		"test_play_billing_logic",
		"test_app_store_logic",
		"test_store_owned_sync",
		"test_playtest_build",
		"test_playtest_metrics",
		"test_color_bottle_icons",
		"test_profiles",
		"test_week_series",
		"test_music_synth",
		"test_unreleased_content",
		"test_no_stray_whitespace",
		"test_english_us_spelling",
		"test_item_names_fit_book",
		"test_experiments",
		"test_safe_insets",
		"test_playtime_big_delta",
		"test_plural_one",
		"test_voiced_lines_listed",
		"test_orders_prefer_lab",
		"test_icon_silhouette",
		"test_emoji_warmer",
		"test_emoji_font_covers_content",
		"test_device_file_recovery",
		"test_pack_ingredients",
		"test_pack_recipes_use_pack_item", "test_music_tracks", "test_placeholders_match", "test_music_loops_and_wav", "test_asset_filenames_known", "test_build_dir_not_exported", "test_voice_docs_current", "test_ocean_pack", "test_bakery_pack", "test_winter_pack", "test_forest_pack", "test_art_hooks",
		"test_bubble_icons_replaced",
		"test_used_keys_translated",
		"test_version_in_sync",
		"test_licenses",
		"test_app_icons",
		"test_voice_text",
		"test_record_discovery",
	]
	for t in tests:
		_current = t
		call(t)
	print("")
	print("==== %d geçti, %d başarısız ====" % [_passes, _fails])
	SaveManager.cleanup_test_storage()
	get_tree().quit(1 if _fails > 0 else 0)


func check(cond: bool, msg: String) -> void:
	if cond:
		_passes += 1
	else:
		_fails += 1
		printerr("FAIL [%s] %s" % [_current, msg])


# ---------------------------------------------------------------- testler

func test_content_valid() -> void:
	var res := ContentValidator.validate(GameData)
	for w in res.warnings:
		print("  uyarı: ", w)
	for e in res.errors:
		printerr("  hata: ", e)
	check(res.errors.is_empty(), "içerik doğrulayıcı %d hata buldu" % res.errors.size())


func test_resolver_order_independent() -> void:
	var r1 := RecipeResolver.resolve("water", "fire", GameData.recipes, GameData.items, [])
	var r2 := RecipeResolver.resolve("fire", "water", GameData.recipes, GameData.items, [])
	check(r1.status == RecipeResolver.Status.OK and r1.result == "steam", "su+ateş = buhar")
	check(r2.result == r1.result, "sıra fark etmemeli")


func test_resolver_none_and_self() -> void:
	var r := RecipeResolver.resolve("water", "air", GameData.recipes, GameData.items, [])
	check(r.status == RecipeResolver.Status.NONE, "su+hava tarif yok -> hapşırık")
	var s := RecipeResolver.resolve("water", "water", GameData.recipes, GameData.items, [])
	check(s.result == "lake", "su+su = göl")


func test_resolver_locked_and_trial() -> void:
	var star := RecipeResolver.resolve("sun", "sun", GameData.recipes, GameData.items, [])
	check(star.status == RecipeResolver.Status.OK, "yıldız deneme tarifi ücretsiz olmalı")
	var tel := RecipeResolver.resolve("glass", "star", GameData.recipes, GameData.items, [])
	check(tel.status == RecipeResolver.Status.LOCKED and tel.pack == "space", "teleskop kilitli olmalı")
	var tel2 := RecipeResolver.resolve("glass", "star", GameData.recipes, GameData.items, ["space"])
	check(tel2.status == RecipeResolver.Status.OK, "uzay paketiyle teleskop açılmalı")


func test_pack_all_unlocks_everything() -> void:
	var saved: Array = SaveManager.device.owned_packs_cache.duplicate()
	SaveManager.device.owned_packs_cache = ["pack_all"]
	check(Store.is_pack_owned("space"), "pack_all -> uzay")
	check(Store.is_pack_owned("dino"), "pack_all -> gelecekteki paketler")
	SaveManager.device.owned_packs_cache = ["pack_space"]
	check(Store.is_pack_owned("space") and not Store.is_pack_owned("ocean"), "tek paket")
	SaveManager.device.owned_packs_cache = saved


func test_reachable_steps() -> void:
	var base := GameData.base_items([])
	var one := RecipeResolver.reachable(base, GameData.recipes, GameData.items, [], 1)
	check(one.has("steam") and not one.has("cloud"), "1 adımda buhar var, bulut yok")
	var two := RecipeResolver.reachable(base, GameData.recipes, GameData.items, [], 2)
	check(two.has("cloud"), "2 adımda bulut")


func test_order_first_is_rain() -> void:
	var rng := RandomNumberGenerator.new()
	var o := OrderManager.pick(GameData.orders, [], ["steam"], GameData.base_items([]), GameData.recipes, GameData.items, [], rng)
	check(o.get("id", "") == "o_rabbit_rain", "ilk sipariş yağmur olmalı (buhar biliniyorken)")


func test_orders_always_doable() -> void:
	# Rastgele keşif yolları boyunca seçilen her sipariş yapılabilir olmalı.
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var base := GameData.base_items([])
	for run in 20:
		var disc: Array = []
		var done: Array = []
		for step in 60:
			var o := OrderManager.pick(GameData.orders, done, disc, base, GameData.recipes, GameData.items, [], rng)
			if not o.is_empty():
				var known := OrderManager.known_list(disc, base)
				var reach := RecipeResolver.reachable(known, GameData.recipes, GameData.items, [], OrderManager.MAX_STEPS)
				check(reach.has(o.wants), "sipariş %s yapılabilir olmalı" % o.id)
				check(o.wants != "telescope", "kilitli teleskop siparişi gelmemeli")
				if rng.randf() < 0.5:
					done.append(o.id)
			# rastgele bir keşif yap
			var known2 := OrderManager.known_list(disc, base)
			var next := RecipeResolver.reachable(known2, GameData.recipes, GameData.items, [], 1)
			var cands: Array = []
			for id in next:
				if not known2.has(id):
					cands.append(id)
			if cands.is_empty():
				break
			disc.append(cands[rng.randi_range(0, cands.size() - 1)])


func test_orders_respect_threshold() -> void:
	var rng := RandomNumberGenerator.new()
	var base := GameData.base_items([])
	var o := OrderManager.pick(GameData.orders, ["o_rabbit_rain"], ["steam"], base, GameData.recipes, GameData.items, [], rng)
	if not o.is_empty():
		check(int(o.min_discoveries) <= 1, "eşik üstü sipariş gelmemeli: %s" % o.id)


func test_hint_levels() -> void:
	var known := GameData.base_items([])
	known.append("steam")
	var h1 := HintManager.hint_for("cloud", 1, GameData.items, GameData.recipes_by_result, known)
	check(h1.category == "weather" and h1.first == "", "1. kademe sadece kategori")
	var h2 := HintManager.hint_for("cloud", 2, GameData.items, GameData.recipes_by_result, known)
	check(h2.first in ["steam", "air"], "2. kademe bir malzeme")
	var h3 := HintManager.hint_for("cloud", 3, GameData.items, GameData.recipes_by_result, known)
	check(h3.second != "" and h3.second != h3.first, "3. kademe ikinci malzeme")


func test_color_mixer_basics() -> void:
	var orange := ColorMixer.mix(ColorMixer.parse_recipe("R1Y1"))
	check(orange.r > 0.9 and orange.g > 0.35 and orange.g < 0.65 and orange.b < 0.15, "kırmızı+sarı turuncu: %s" % orange)
	var green := ColorMixer.mix(ColorMixer.parse_recipe("Y1B1"))
	check(green.g > green.r and green.g > green.b, "sarı+mavi yeşil: %s" % green)
	var purple := ColorMixer.mix(ColorMixer.parse_recipe("R1B1"))
	check(purple.r > purple.g and purple.b > purple.g, "kırmızı+mavi mor: %s" % purple)
	var gray := ColorMixer.mix(ColorMixer.parse_recipe("W1K1"))
	check(absf(gray.r - gray.g) < 0.05 and gray.r > 0.3 and gray.r < 0.7, "beyaz+siyah gri: %s" % gray)
	var same := ColorMixer.mix(ColorMixer.parse_recipe("R2Y2"))
	check(ColorMixer.distance(same, orange) < 0.001, "oran aynıysa renk aynı")
	check(ColorMixer.parse_recipe("R2Y1").R == 2, "tarif ayrıştırma")


func test_color_orders_self_match() -> void:
	# Farklı tarifler birbirine tolerans içinde karışmamalı (çocuk yanlış rengi "doğru" saymasın).
	for a in GameData.color_orders:
		var ca := ColorMixer.mix(a.drops)
		for b in GameData.color_orders:
			if a.id >= b.id:
				continue
			var cb := ColorMixer.mix(b.drops)
			var d := ColorMixer.distance(ca, cb)
			check(d > maxf(a.tolerance, b.tolerance), "%s ile %s çok yakın (%.3f)" % [a.id, b.id, d])


func test_unknown_ids_set_aside() -> void:
	var d := SaveManager.default_data()
	d.discovered = ["steam", "ghost_item", "cloud", "steam"]
	check(SaveManager.set_aside_unknown(d, GameData.items), "bilinmeyen keşif değişiklik sayılır")
	check(d.discovered == ["steam", "cloud"] and d.unknown_discovered == ["ghost_item"], "bilinmeyen keşif kenara kondu, tekrar ayıklandı: %s" % [d.discovered])
	check(not SaveManager.set_aside_unknown(d, GameData.items), "ikinci yüklemede değişiklik yok")
	var later := GameData.items.duplicate()
	later["ghost_item"] = {"pack": "home"}
	check(SaveManager.set_aside_unknown(d, later) and d.discovered.has("ghost_item") and d.unknown_discovered.is_empty(),
		"öğe yeniden tanınınca keşif geri döner")


func test_save_migrate() -> void:
	var old := {"discovered": ["steam"], "stars": 5.0, "settings": {"lang": "en"}}
	var d := SaveManager.migrate(old)
	check(d.version == SaveManager.VERSION, "sürüm güncellenmeli")
	check(d.stars == 5 and typeof(d.stars) == TYPE_INT, "yıldız int olmalı")
	check(d.settings.lang == "en" and d.settings.has("sfx_vol"), "ayarlar birleştirilmeli")
	check(d.hints == SaveManager.START_HINTS, "eksik alanlar varsayılanla dolmalı")


func test_save_roundtrip() -> void:
	var prev_path := SaveManager.path
	var prev_data: Dictionary = SaveManager.data.duplicate(true)
	SaveManager.path = "user://test_save.json"
	SaveManager.data = SaveManager.default_data()
	SaveManager.discover("steam")
	SaveManager.add_stars(3)
	SaveManager.save_now()
	SaveManager.data = {}
	SaveManager.load_game()
	check(SaveManager.is_known("steam"), "keşif kaydedilmeli")
	check(SaveManager.stars() == 3, "yıldız kaydedilmeli")
	check(not SaveManager.discover("steam"), "ikinci keşif yeni sayılmamalı")
	DirAccess.remove_absolute(SaveManager.path)
	SaveManager.path = prev_path
	SaveManager.data = prev_data


func test_number_words() -> void:
	check(Loc.number_words(12, "tr") == "on iki", "on iki")
	check(Loc.number_words(7, "tr") == "yedi", "yedi")
	check(Loc.number_words(40, "tr") == "kırk", "kırk")
	check(Loc.number_words(15, "en") == "fifteen", "fifteen")
	check(Loc.number_words(23, "en") == "twenty-three", "twenty-three")


func test_home_lab_size() -> void:
	var n := GameData.discoverable_in_pack("home").size()
	print("  Ev Laboratuvarı keşif sayısı: ", n, " · tarif sayısı: ", GameData.recipes.size())
	check(n >= 60, "Ev Laboratuvarı en az 60 keşif içermeli (%d)" % n)


func test_suggest_pair() -> void:
	var known := GameData.base_items([])
	var r := HintManager.suggest_pair(known, GameData.recipes, GameData.items, [])
	check(not r.is_empty() and known.has(r.a) and known.has(r.b), "öneri bilinen iki malzemeden oluşmalı")
	check(not known.has(r.result), "öneri yeni bir keşif olmalı")
	# Sipariş tercih edilir: yağmur isteniyorsa önce bulut (ara adım)
	var k2: Array = known.duplicate()
	k2.append("steam")
	var r2 := HintManager.suggest_pair(k2, GameData.recipes, GameData.items, [], "rain")
	check(r2.get("result", "") == "cloud", "yağmur siparişi için önce bulut önerilmeli: %s" % r2)
	k2.append("cloud")
	var r3 := HintManager.suggest_pair(k2, GameData.recipes, GameData.items, [], "rain")
	check(r3.get("result", "") == "rain", "bulut biliniyorsa doğrudan yağmur önerilmeli")
	# Kilitli öğe önerilmemeli
	var all_known: Array = known.duplicate()
	all_known.append_array(["sun", "star", "sand", "glass", "fire"])
	for i in 200:
		var s := HintManager.suggest_pair(all_known, GameData.recipes, GameData.items, [])
		if s.is_empty():
			break
		check(RecipeResolver.is_available(GameData.item(s.result), []), "kilitli öneri: %s" % s.result)
		all_known.append(s.result)
	check(all_known.size() >= 4 + GameData.discoverable_in_pack("home").size(), "önerileri izleyerek tüm Ev Laboratuvarı bitirilebilmeli (%d)" % all_known.size())
	# Paket laboratuvarında o paketin tarifi önerilir (Ev'de yapılacak iş kalmış olsa bile)
	var sp: Array = GameData.base_items(["space"])
	sp.append_array(["sun", "star", "sand", "glass", "fire"])
	var home_first := HintManager.suggest_pair(sp, GameData.recipes, GameData.items, ["space"])
	var in_space := HintManager.suggest_pair(sp, GameData.recipes, GameData.items, ["space"], "", "space")
	check(GameData.pack_of(home_first.get("result", "")) == "home", "Ev laboratuvarında Ev tarifi önerilir: %s" % home_first)
	check(GameData.pack_of(in_space.get("result", "")) == "space", "Uzay laboratuvarında Uzay tarifi önerilir: %s" % in_space)
	# Aynı paket içinde CSV'de önce gelen (temel) tarif: başlangıçta su + ateş = buhar
	check(HintManager.suggest_pair(GameData.base_items([]), GameData.recipes, GameData.items, []).get("result", "") == GameData.recipes.values().filter(func(r): return GameData.base_items([]).has(r.a) and GameData.base_items([]).has(r.b))[0].result, "en temel tarif önce önerilir")


func test_save_backup_recovery() -> void:
	var prev_path := SaveManager.path
	var prev_data: Dictionary = SaveManager.data.duplicate(true)
	SaveManager.path = "user://test_backup.json"
	SaveManager.data = SaveManager.default_data()
	SaveManager.discover("steam")
	SaveManager.save_now()
	SaveManager.discover("mud")
	SaveManager.save_now()   # önceki kayıt .bak olur
	check(FileAccess.file_exists(SaveManager.path + ".bak"), "yedek oluşmalı")
	var f := FileAccess.open(SaveManager.path, FileAccess.WRITE)
	f.store_string("{bozuk json")
	f.close()
	SaveManager.load_game()
	check(SaveManager.is_known("steam"), "bozuk kayıtta yedekten dönülmeli")
	DirAccess.remove_absolute(SaveManager.path)
	DirAccess.remove_absolute(SaveManager.path + ".bak")
	SaveManager.path = prev_path
	SaveManager.data = prev_data

func _play_backend() -> Array:
	var be := PlayBillingBackend.new()
	add_child(be)
	var fake: Node = load("res://tests/FakeBillingClient.gd").new()
	be.add_child(fake)
	be.client = fake
	be._ready_flag = true
	return [be, fake]


func test_play_billing_logic() -> void:
	var pair := _play_backend()
	var be: PlayBillingBackend = pair[0]
	var fake = pair[1]
	var granted: Array = []
	var pending: Array = []
	var failed: Array = []
	be.purchased.connect(func(id): granted.append(id))
	be.purchase_pending.connect(func(id): pending.append(id))
	be.purchase_failed.connect(func(id, r): failed.append(r))
	# Onaylanmamış başarılı satın alma -> içerik açılır + acknowledge çağrılır
	be._on_purchase_updated({"response_code": 0, "purchases": [
		{"product_ids": ["pack_space"], "purchase_state": 1, "is_acknowledged": false, "purchase_token": "tok1"}]})
	check(granted == ["pack_space"], "PURCHASED -> içerik açılmalı")
	check(fake.acknowledged == ["tok1"], "onaylanmamış satın alma acknowledge edilmeli")
	# Zaten onaylı -> tekrar acknowledge yok
	be._on_purchase_updated({"response_code": 0, "purchases": [
		{"product_ids": ["pack_all"], "purchase_state": 1, "is_acknowledged": true, "purchase_token": "tok2"}]})
	check(fake.acknowledged.size() == 1, "onaylı satın alma tekrar onaylanmamalı")
	# Bekleyen ödeme -> içerik açılmaz
	be._on_purchase_updated({"response_code": 0, "purchases": [
		{"product_ids": ["pack_dino"], "purchase_state": 2, "is_acknowledged": false, "purchase_token": "tok3"}]})
	check(pending == ["pack_dino"] and not granted.has("pack_dino"), "PENDING içerik açmamalı")
	# Kullanıcı iptali
	be._on_purchase_updated({"response_code": 1, "purchases": []})
	check(failed.has("cancelled"), "iptal bildirilmeli")
	# Fiyatlar: eklenti 3.3 yanıt biçimi (Utils.kt productDetailsToDictionary)
	var prices_got := {}
	be.prices_updated.connect(func(p): prices_got.merge(p, true))
	be._on_product_details({"response_code": 0, "debug_message": "", "unfetched_products": [], "product_details": [
		{"product_id": "pack_space", "one_time_purchase_offer_details_list": [{"formatted_price": "₺49,99", "price_amount_micros": 49990000}], "subscription_offer_details": null},
		{"product_id": "pack_all", "one_time_purchase_offer_details_list": null}]})
	check(prices_got.get("pack_space", "") == "₺49,99", "Play fiyatı teklif listesinden okunur (%s)" % prices_got)
	check(prices_got.get("pack_all", "x") == "", "teklif listesi boşsa fiyat boş (çökme yok)")
	# purchase() zaten sahip -> açılır
	fake.purchase_result = {"response_code": 7, "debug_message": ""}
	be.purchase("pack_ocean")
	check(granted.has("pack_ocean"), "ITEM_ALREADY_OWNED içerik açmalı")
	# Geri yükleme listesi
	var lists: Array = []
	be.owned_list.connect(func(ids, auth): lists.append([ids, auth]))
	be._on_query_purchases({"response_code": 0, "purchases": [
		{"product_ids": ["pack_space"], "purchase_state": 1, "is_acknowledged": true}]})
	check(lists.size() == 1 and lists[0][0] == ["pack_space"] and lists[0][1], "sorgu yetkili sahiplik listesi vermeli")
	be._on_query_purchases({"response_code": 6, "purchases": []})
	check(lists[1][1] == false, "hatalı sorgu yetkili sayılmamalı (önbellek silinmesin)")
	# Uygulamaya dönüşte (bağlıyken) satın almalar yeniden sorgulanır
	var q0: int = fake.purchase_queries
	be._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(fake.purchase_queries == q0 + 1, "dönüşte satın almalar sorgulanır")
	# Bağlantı koparsa: satın alma reddedilir ama hemen yeniden bağlanmayı dener; zamanlayıcı da kurulur
	be._on_disconnected()
	check(be._reconnect_pending, "kopunca yeniden bağlanma zamanlandı")
	be._reconnect_pending = false   # zamanlayıcıyı beklemeden purchase yolunu dene
	var c0: int = fake.connects
	be.purchase("pack_space")
	check(failed.has("not_connected") and fake.connects == c0 + 1, "bağlı değilken satın alma yeniden bağlanmayı tetikler")
	be._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(fake.connects == c0 + 2, "bağlı değilken dönüşte yeniden bağlanılır")
	be._on_connected()
	check(be._ready_flag and be._retries == 0, "bağlanınca deneme sayacı sıfırlanır")
	check(PlayBillingBackend.reconnect_delay(0) == 2.0 and PlayBillingBackend.reconnect_delay(3) == 16.0 \
		and PlayBillingBackend.reconnect_delay(20) == 60.0, "yeniden bağlanma aralığı artar, 60 sn'de durur")
	be.queue_free()


func test_app_store_logic() -> void:
	# iOS StoreKit 2 eklentisi (hrk4649/godot_ios_plugin_iap 0.4.0); yanıt biçimleri eklentinin SwiftClass.swift'inden
	var fake = load("res://tests/FakeIOSInAppPurchase.gd").new()
	var be := AppStoreBackend.new()
	be.store = fake
	add_child(be)
	var granted: Array = []
	var prices: Dictionary = {}
	var owned: Array = []
	var pending: Array = []
	var failed: Array = []
	var done := [0]
	be.purchased.connect(func(id): granted.append(id))
	be.prices_updated.connect(func(p): prices.merge(p))
	be.owned_list.connect(func(ids, a): owned.append([ids, a]))
	be.purchase_pending.connect(func(id): pending.append(id))
	be.purchase_failed.connect(func(id, r): failed.append([id, r]))
	be.restore_done.connect(func(): done[0] += 1)
	be.start(PackedStringArray(["pack_all", "pack_space"]))
	check(fake.kinds() == ["startUpdateTask", "products", "purchasedProducts"],
			"açılışta güncelleme görevi, fiyatlar ve haklar istenir (%s)" % [fake.kinds()])
	var ids_sent = fake.requests[1][1].get("productIDs")
	check(ids_sent is Array and ids_sent == ["pack_all", "pack_space"],
			"ürün kimlikleri dizi olarak gider (eklenti PackedStringArray'i çeviremez)")
	var conns: Array = fake.get_signal_connection_list("response")
	check(conns.size() == 1 and (int(conns[0].flags) & CONNECT_DEFERRED) != 0,
			"yanıtlar ertelenmiş bağlantıyla ana iş parçacığına gelir")
	be.start(PackedStringArray(["pack_all", "pack_space"]))
	check(fake.get_signal_connection_list("response").size() == 1, "ikinci başlatmada bağlantı çoğalmaz")
	# Fiyatlar: displayPrice mağazanın yerel biçimi
	be._on_response("products", {"request": "products", "result": "error", "error": "offline"})
	check(prices.is_empty() and not be._have_prices, "fiyat alınamazsa boş kalır")
	var n: int = fake.requests.size()
	be._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(fake.requests.size() == n + 1 and fake.requests.back()[0] == "products", "fiyat yoksa dönüşte yeniden istenir")
	be._on_response("products", {"request": "products", "result": "success", "products": [
			{"id": "pack_all", "displayPrice": "₺199,99", "type": "Non-Consumable"},
			{"id": "pack_space", "displayPrice": "₺49,99", "type": "Non-Consumable"}]})
	check(prices == {"pack_all": "₺199,99", "pack_space": "₺49,99"}, "iOS fiyatları eşlenir (%s)" % [prices])
	n = fake.requests.size()
	be._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(fake.requests.size() == n, "fiyatlar varken dönüşte istek yok")
	# Satın alma: başarı, vazgeçme, aile onayı bekleme ve sonradan onay, hata
	be.purchase("pack_space")
	check(fake.requests.back() == ["purchase", {"productID": "pack_space"}], "satın alma eklentiye gider")
	be._on_response("purchase", {"request": "purchase", "result": "success", "productID": "pack_space",
			"productType": "Non-Consumable", "jwsRepresentation": "x"})
	check(granted == ["pack_space"] and be._buying == "", "iOS satın alma içerik açar")
	be.purchase("pack_dino")
	be._on_response("purchase", {"request": "purchase", "result": "userCancelled", "productID": "pack_dino"})
	check(failed == [["pack_dino", "cancelled"]], "vazgeçince hata gösterilmez (%s)" % [failed])
	be.purchase("pack_ocean")
	be._on_response("purchase", {"request": "purchase", "result": "pending", "productID": "pack_ocean"})
	check(pending == ["pack_ocean"] and not granted.has("pack_ocean"), "aile onayı beklenirken paket açılmaz")
	be._on_response("purchase", {"request": "purchase", "result": "success", "productID": "pack_ocean"})
	check(granted.has("pack_ocean"), "onay gelince (Transaction.updates) paket açılır")
	be.purchase("pack_winter")
	be._on_response("purchase", {"request": "purchase", "result": "error", "error": "The network connection was lost."})
	check(failed.back() == ["pack_winter", "app_store_error"], "kimliksiz hata yanıtı bekleyen ürüne yazılır (%s)" % [failed.back()])
	check(ParentZoneScreen.purchase_fail_key("app_store_error") == "ui.purchase_fail_ios", "iOS hata mesajı iki nedeni söyler")
	fake.reply = 1
	be.purchase("pack_forest")
	check(failed.back() == ["pack_forest", "app_store_error"] and be._buying == "", "eklenti isteği reddederse sessiz kalınmaz")
	fake.reply = 0
	# Haklar: dolu liste tamdır; boş liste (Apple kimliği yok, eşitlenmemiş) önbelleği silmez
	be._on_response("purchasedProducts", {"request": "purchasedProducts", "result": "success", "productIDs": ["pack_all"]})
	check(owned.back() == [["pack_all"], true], "dolu hak listesi tam liste sayılır")
	be._on_response("purchasedProducts", {"request": "purchasedProducts", "result": "success", "productIDs": []})
	check(owned.back() == [[], false], "boş hak listesi yalnız ekleme sayılır")
	# İade: güncel liste istenir, boş olsa da tamdır
	n = fake.requests.size()
	be._on_response("purchase", {"request": "purchase", "result": "revoked", "productID": "pack_space"})
	check(fake.requests.size() == n + 1 and fake.requests.back()[0] == "purchasedProducts" and granted.count("pack_space") == 1,
			"iade bildirimi hak listesini yeniden okutur")
	be._on_response("purchasedProducts", {"request": "purchasedProducts", "result": "success", "productIDs": []})
	check(owned.back() == [[], true], "iadeden sonraki liste boş olsa da tamdır")
	# Geri yükleme: AppStore.sync() -> hak listesi -> bitti
	be.restore()
	check(fake.requests.back()[0] == "appStoreSync" and done[0] == 0, "geri yükleme App Store eşitlemesiyle başlar")
	be._on_response("appStoreSync", {"request": "appStoreSync", "result": "success"})
	check(fake.requests.back()[0] == "purchasedProducts" and done[0] == 0, "eşitlemeden sonra haklar okunur")
	be._on_response("purchasedProducts", {"request": "purchasedProducts", "result": "success", "productIDs": []})
	check(owned.back() == [[], true] and done[0] == 1, "eşitleme sonrası liste tam, geri yükleme biter")
	be.restore()
	be._on_response("appStoreSync", {"request": "appStoreSync", "result": "error", "error": "userCancelled"})
	be._on_response("purchasedProducts", {"request": "purchasedProducts", "result": "success", "productIDs": []})
	check(owned.back() == [[], false] and done[0] == 2, "Apple kimliği sorusundan vazgeçilse de bekleme biter, önbellek kalır")
	be.queue_free()


## Web deneme sürümünde satıştaki paketler açık; "playtest" etiketi yalnız Web ön ayarında olabilir.
## Örnek "yakında" paketi: belirli bir paket adı yazılmaz, o paket yayına alınınca test bozulmasın.
func _a_soon_pack() -> String:
	for p in GameData.pack_ids:
		if GameData.packs[p].status == "soon" and GameData.packs[p].product_id != "":
			return p
	return ""


func test_playtest_build() -> void:
	check(not Store.playtest, "test çalıştırmasında deneme kipi kapalı")
	var saved: Array = SaveManager.device.owned_packs_cache.duplicate()
	SaveManager.device.owned_packs_cache = []
	check(not Store.is_pack_owned("space"), "satın almadan uzay kapalı")
	Store.playtest = true
	check(Store.is_pack_owned("space") and Store.is_pack_owned("dino"), "deneme sürümünde satıştaki paketler açık")
	check(not Store.is_pack_owned(_a_soon_pack()), "deneme sürümünde de 'yakında' paketi kapalı (%s)" % _a_soon_pack())
	Store.playtest = false
	SaveManager.device.owned_packs_cache = saved
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "export_presets.cfg okunur")
	var web := 0
	for s in cfg.get_sections():
		if s.ends_with(".options"):
			continue
		var platform := str(cfg.get_value(s, "platform", ""))
		var tagged := str(cfg.get_value(s, "custom_features", "")).split(",", false).has("playtest")
		if platform == "Web":
			web += 1
			check(tagged, "%s Web ön ayarı deneme etiketli" % s)
			check(cfg.get_value(s + ".options", "variant/thread_support", true) == false,
				"%s Web iş parçacıksız (her statik sunucuda çalışır, özel başlık gerekmez)" % s)
		else:
			check(not tagged, "%s (%s) deneme etiketi taşımaz: paketler bedava açılırdı" % [s, platform])
	check(web == 1, "bir Web deneme ön ayarı (%d)" % web)


func test_playtest_metrics() -> void:
	var d := {"stats": {"first_open": 1000, "mixes": 5, "sneezes": 2, "hints_used": 1},
		"discovery_log": {"steam": 1700.0, "mud": 1012, "lava": 1300}, "playtime": {"2026-12-16": 125}}
	var m := SaveManager.test_metrics(d)
	check(m.known and m.first_discovery_sec == 12, "ilk keşfe kadar 12 sn (%d)" % m.first_discovery_sec)
	check(m.first_minutes_count == 2 and m.discoveries == 3, "ilk 10 dakikada 2 keşif, toplam 3")
	check(m.mixes == 5 and m.sneezes == 2 and m.hints_used == 1 and m.minutes == 2, "sayaçlar ve süre")
	d.stats.first_open = -1
	m = SaveManager.test_metrics(d)
	check(not m.known and m.first_discovery_sec == -1 and m.first_minutes_count == 0, "başlangıcı bilinmeyen eski kayıt")
	check(ParentZoneScreen.test_metric_lines(m)[0] == Loc.t("test.unknown_start"), "bilinmeyen başlangıç yazısı")
	m = SaveManager.test_metrics({"stats": {"first_open": 1000}, "discovery_log": {}, "playtime": {}})
	check(m.first_discovery_sec == -1 and ParentZoneScreen.test_metric_lines(m)[0].contains("—"), "henüz keşif yok: —")
	# Eski kayıt (stats alanı yok ya da eksik) yeni alanları varsayılanla alır
	var old := SaveManager.migrate({"stats": {"mixes": 3}})
	check(int(old.stats.mixes) == 3 and int(old.stats.first_open) == 0 and old.stats.has("sneezes"), "stats eksik alanları tamamlanır")
	# İlk açılış: boş kayıtta zaman, keşfi olan eski kayıtta -1; bir kez yazılır
	var prev: Dictionary = SaveManager.data
	SaveManager.data = SaveManager.default_data()
	SaveManager.mark_first_open()
	var t := int(SaveManager.data.stats.first_open)
	check(t > 0, "yeni çocuk: ilk açılış zamanı yazıldı")
	SaveManager.data.stats.first_open = 5
	SaveManager.mark_first_open()
	check(int(SaveManager.data.stats.first_open) == 5, "ilk açılış bir kez yazılır")
	SaveManager.data = SaveManager.default_data()
	SaveManager.data.discovered = ["steam"]
	SaveManager.mark_first_open()
	check(int(SaveManager.data.stats.first_open) == -1, "keşfi olan eski kayıt: başlangıç bilinmiyor")
	# Kapalı testte her çocuktan sonra "İlerlemeyi sıfırla" (docs/PLAYTEST.md): ölçümler de sıfırlanır,
	# laboratuvar yeniden açılınca sayım baştan başlar.
	SaveManager.data.stats.mixes = 7
	SaveManager.data.settings.time_limit_min = 30
	SaveManager.reset_progress()
	check(int(SaveManager.data.stats.mixes) == 0 and int(SaveManager.data.stats.first_open) == 0, "sıfırlama ölçümleri de sıfırlar")
	check(int(SaveManager.data.settings.time_limit_min) == 30, "sıfırlama ayarları korur")
	SaveManager.mark_first_open()
	check(int(SaveManager.data.stats.first_open) > 0, "sıfırlamadan sonra yeni çocuk gibi ölçülür")
	SaveManager.data = prev
	check(ParentZoneScreen.show_test_metrics(), "hata ayıklama derlemesinde ölçümler görünür")


## Renk körü çocuk şişeleri renkten değil nesneden ayırabilsin: her şişede ayrı bir nesne.
func test_color_bottle_icons() -> void:
	var seen := {}
	for k in ColorMixer.DROPS:
		var icon: String = ColorMixer.DROP_ICONS.get(k, "")
		check(icon != "" and not seen.has(icon), "renk şişesi %s nesnesi var ve tekrar etmiyor (%s)" % [k, icon])
		seen[icon] = true


func test_store_owned_sync() -> void:
	var saved: Array = SaveManager.device.owned_packs_cache.duplicate()
	SaveManager.device.owned_packs_cache = ["pack_space", "pack_all"]
	# Mağaza yetkili listede pack_all yok (iade edildi) -> kapanmalı
	Store._on_owned_list(["pack_space"], true)
	check(SaveManager.device.owned_packs_cache == ["pack_space"], "iade edilen ürün önbellekten düşmeli")
	var soon_product: String = GameData.packs[_a_soon_pack()].product_id if _a_soon_pack() != "" else "pack_yakinda_yok"
	Store._on_owned_list(["pack_all", soon_product, "hile_urun"], false)
	var c: Array = SaveManager.device.owned_packs_cache
	check(c.has("pack_all") and not c.has("hile_urun") and not c.has(soon_product), "bilinmeyen ve henüz satışta olmayan ürünler yok sayılmalı")
	Store._grant("bilinmeyen")
	check(not SaveManager.device.owned_packs_cache.has("bilinmeyen"), "bilinmeyen ürün verilmemeli")
	# Liste her açılışta/dönüşte gelir: yalnız yeni açılan ürün için "tamamlandı" yayılır (ekranlar boşuna yenilenmesin)
	var done: Array = []
	var on_done := func(id): done.append(id)
	Store.purchase_completed.connect(on_done)
	SaveManager.device.owned_packs_cache = ["pack_space"]
	Store._on_owned_list(["pack_space"], true)
	check(done.is_empty(), "zaten sahip olunan ürün için tamamlandı yayılmaz")
	Store._on_owned_list(["pack_space", "pack_dino", "pack_dino"], true)
	check(done == ["pack_dino"], "yeni ürün için bir kez yayılır (%s)" % [done])
	Store.purchase_completed.disconnect(on_done)
	SaveManager.device.owned_packs_cache = saved
	# Başarısız satın alma mesajı: vazgeçmede sessiz, bağlantı yokken yol gösterici, diğerlerinde genel
	check(ParentZoneScreen.purchase_fail_key("cancelled") == "", "vazgeçince hata gösterilmez")
	check(ParentZoneScreen.purchase_fail_key("not_connected") == "ui.store_offline" \
		and ParentZoneScreen.purchase_fail_key("unavailable") == "ui.store_offline", "bağlantı yok mesajı")
	check(ParentZoneScreen.purchase_fail_key("6") == "ui.purchase_fail" and Loc.has_key("ui.store_offline", "en"), "genel hata mesajı")
	check(ParentZoneScreen.pack_blurb("all") == Loc.t("learn.all") \
		and ParentZoneScreen.pack_blurb("space").begins_with(Loc.t("ui.learn_outcomes")), "Sonsuz Kazan açıklaması soru kalıbı olmadan")

func test_profiles() -> void:
	SaveManager.use_test_storage("profile_test")
	SaveManager.set_setting("lang", "en")
	SaveManager.set_setting("time_limit_min", 30)
	SaveManager.discover("steam")
	SaveManager.device.owned_packs_cache = ["pack_space"]
	check(SaveManager.profile_path("p1").ends_with("profile_test_save.json"), "ilk profil eski dosya adını kullanır")
	var p2 := SaveManager.add_profile()
	check(p2 == "p2" and SaveManager.profiles().size() == 2, "ikinci profil eklendi")
	check(SaveManager.profile(p2).avatar != SaveManager.profile("p1").avatar, "yeni profile farklı avatar")
	SaveManager.switch_profile(p2)
	check(SaveManager.active_profile() == "p2" and not SaveManager.is_known("steam"), "yeni profilin ilerlemesi boş")
	check(SaveManager.setting("lang") == "en" and int(SaveManager.setting("time_limit_min")) == 30, "ayarlar kopyalandı")
	check(Store.is_pack_owned("space"), "satın alımlar profiller arasında ortak")
	SaveManager.discover("mud")
	SaveManager.switch_profile("p1")
	check(SaveManager.is_known("steam") and not SaveManager.is_known("mud"), "profiller birbirinden ayrı")
	check(SaveManager.profile_summary("p2").discovered == 1, "profil özeti diğer dosyadan okunur")
	var p3 := SaveManager.add_profile()
	check(p3 == "p3" and SaveManager.add_profile() == "", "en fazla 3 profil")
	SaveManager.switch_profile("p3")
	check(SaveManager.delete_profile("p3") and SaveManager.active_profile() != "p3", "etkin profil silinince başka profile geçilir")
	check(not FileAccess.file_exists(SaveManager.profile_path("p3")), "silinen profilin dosyası kalkar")
	SaveManager.delete_profile("p2")
	check(not SaveManager.delete_profile("p1"), "son profil silinemez")
	# Yeniden yükleme: cihaz dosyası kalıcı
	SaveManager.add_profile("🐼")
	SaveManager.load_device()
	check(SaveManager.profiles().size() == 2 and SaveManager.owned_packs() == ["pack_space"], "cihaz dosyası kalıcı")
	SaveManager.cleanup_test_storage()
	SaveManager.use_test_storage("unit_test")

func test_week_series() -> void:
	var now := int(Time.get_unix_time_from_system())
	var log := {"a": now, "b": now - 60, "c": now - 2 * 86400, "d": now - 30 * 86400}
	var today := Settings.today()
	var ws := WeekChart.week_series(log, {today: 600.0}, "tr", now)
	check(ws.days.size() == 7 and ws.discoveries.size() == 7, "7 gün")
	check(ws.discoveries[6] == 2 and ws.discoveries[4] == 1, "keşifler doğru güne düşer: %s" % [ws.discoveries])
	check(ws.keys[6] == today, "son gün bugün (%s / %s)" % [ws.keys[6], today])
	check(ws.minutes[6] == 10, "oyun süresi dakikaya çevrilir")
	var total := 0
	for x in ws.discoveries:
		total += x
	check(total == 3, "7 günden eski keşif sayılmaz")

func test_music_synth() -> void:
	var t0 := Time.get_ticks_msec()
	var s := MusicSynth.generate("lab_home")
	var ms := Time.get_ticks_msec() - t0
	print("  müzik üretimi: %d ms, %.1f sn" % [ms, s.data.size() / 2.0 / MusicSynth.RATE])
	check(s.loop_mode == AudioStreamWAV.LOOP_FORWARD and s.data.size() > MusicSynth.RATE * 2 * 10, "en az 10 sn döngülü müzik")
	var s2 := MusicSynth.generate("lab_home")
	check(s.data == s2.data, "aynı parça her seferinde aynı (belirlenimci)")
	check(MusicSynth.generate("lab_space").data != s.data, "parçalar farklı")
	# Godot 4.7 loop_end karesini de okur: döngü sonu verinin içinde olmalı (dışı Android'de ses iş parçacığını çökertir)
	var frames := s.data.size() / 2
	check(s.loop_end == roundi(4 * 8 * 60.0 / 96.0 * MusicSynth.RATE) and s.loop_end + MusicSynth.LOOP_PAD == frames, "müzik döngüsü 20 sn, ardında dolgu kareleri var")
	var seam := true
	for i in MusicSynth.LOOP_PAD:
		seam = seam and s.data.decode_s16((s.loop_end + i) * 2) == s.data.decode_s16(i * 2)
	check(seam, "döngü sonundaki kareler baştakilerin kopyası (dikişsiz döngü)")
	# Uygulamanın kurduğu her WAV: ya döngüsüz ya da döngü sonu son karede ya da öncesinde
	var bad: Array[String] = []
	for k in Audio._sfx:
		var w: AudioStreamWAV = Audio._sfx[k]
		if w.loop_mode != AudioStreamWAV.LOOP_DISABLED and w.loop_end > w.data.size() / 2 - 1:
			bad.append(k)
	check(bad.is_empty(), "efektlerde taşan döngü yok %s" % [bad])

func test_unreleased_content() -> void:
	# Oyun: "soon" paketlerin içeriği yüklenmez -> satılmayan paket için "büyüğünü çağır" çıkmaz.
	for id in GameData.items:
		check(GameData.packs[GameData.items[id].pack].status != "soon", "yayında olmayan paketin öğesi oyunda yok: %s" % id)
	# Dinozor yayında (karar #48): alınmamışsa tarifi kilitli, alınınca açık
	check(GameData.has_item("trex"), "Dinozor öğeleri oyunda")
	var r := RecipeResolver.resolve("fossil", "sand", GameData.recipes, GameData.items, [])
	check(r.status == RecipeResolver.Status.LOCKED and r.pack == "dino", "Dinozor alınmadan fosil + kum kilitli")
	r = RecipeResolver.resolve("fossil", "sand", GameData.recipes, GameData.items, ["dino"])
	check(r.status == RecipeResolver.Status.OK and r.result == "lizard", "Dinozor ile fosil + kum = kertenkele")
	for o in GameData.orders:
		check(GameData.has_item(o.wants), "sipariş yayındaki öğeyi ister: %s" % o.id)
	# Taslak: tüm paketlerle doğrulanır.
	var full: Node = load("res://scripts/autoload/GameData.gd").new()
	full.include_unreleased = true
	full.load_all(GameData.DATA_DIR)
	var res := ContentValidator.validate(full)
	for e in res.errors:
		printerr("  taslak hata: ", e)
	check(res.errors.is_empty(), "taslak paketler dahil içerik hatasız (%d hata)" % res.errors.size())
	print("  Dinozor: %d keşif" % full.discoverable_in_pack("dino").size())
	full.free()

func test_no_stray_whitespace() -> void:
	var bad := 0
	for lang in GameData.strings:
		for k in GameData.strings[lang]:
			var t: String = GameData.strings[lang][k]
			if t.contains("\r") or t != t.strip_edges():
				bad += 1
				printerr("  boşluk/satır sonu artığı: [%s] %s" % [lang, k])
	check(bad == 0, "çeviri metinlerinde baş/son boşluk veya \\r yok")

func test_english_us_spelling() -> void:
	# İngilizce metinler baştan beri Amerikan yazımıyla (color, favorite, gray); karışık yazım mağazada özensiz görünür
	var uk := RegEx.create_from_string("(?i)\\b\\w*(colour|flavour|favourite|neighbour|honour|fibre|metre|centre|theatre|travell|mould|jewellery|aluminium)\\w*\\b|\\bgrey\\b")
	var bad := 0
	var en: Dictionary = GameData.strings.get("en", {})
	for k in en:
		var m := uk.search(String(en[k]))
		if m:
			bad += 1
			printerr("  İngiliz yazımı: %s (%s)" % [k, m.get_string()])
	check(bad == 0, "İngilizce metinler Amerikan yazımıyla (color, meter, fiber...)")
	check(uk.search("A colourful kilometre") != null and uk.search("A colorful kilometer") == null, "yazım denetimi İngiliz yazımını yakalar")

func test_item_names_fit_book() -> void:
	# Kitap hücresi: 122 px genişlik, en çok 2 satır, en küçük 15 punto (BookScreen._make_cell)
	var font: Font = ThemeDB.fallback_font
	var bad := 0
	for lang in GameData.strings:
		for k in GameData.strings[lang]:
			if not String(k).begins_with("item."):
				continue
			var t: String = GameData.strings[lang][k]
			if UI.text_lines(t, font, 15, 122) > 2 or UI.widest_word(t, font, 15) > 122:
				bad += 1
				printerr("  kitapta sığmayan ad: [%s] %s = %s" % [lang, k, t])
			# Keşif penceresi: 500 px, tek satır, en küçük 34 punto (DiscoveryPopup.build)
			if UI.text_lines(t, font, 34, 500) > 1:
				bad += 1
				printerr("  keşif penceresine sığmayan ad: [%s] %s = %s" % [lang, k, t])
	check(bad == 0, "tüm öğe adları kitap hücresine 2 satırda sığar")
	check(UI.text_lines("Uzun Boyunlu Dinozor", font, 20, 122) > 2, "ölçüm uzun adı 20 puntoda taşan olarak görür")
	var l := Label.new()
	l.text = "Paleontologist"
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", 22)
	UI.fit_label(l, 122, 2, 12)
	check(UI.widest_word(l.text, font, l.get_theme_font_size("font_size")) <= 122,
		"tek uzun kelime ortadan bölünmez, punto küçülür")
	l.free()


func test_experiments() -> void:
	var full: Node = load("res://scripts/autoload/GameData.gd").new()
	full.include_unreleased = true
	full.load_all(GameData.DATA_DIR)
	check(full.experiments.size() >= 10, "en az 10 deney kartı")
	var ids := {}
	for e in full.experiments:
		check(not ids.has(e.id), "deney id tekrar etmez: %s" % e.id)
		ids[e.id] = true
		check(e.unlock == "" or full.has_item(e.unlock), "deney kilidi var olan öğe: %s" % e.id)
		for lang in ["tr", "en"]:
			for part in ["title", "need", "do", "why"]:
				var k := "exp.%s.%s" % [e.id, part]
				check(full.strings[lang].has(k) and full.strings[lang][k] != "", "çeviri var: [%s] %s" % [lang, k])
		# experiments.csv kuralı: ateş, sıcak su, kesici alet yok (gerekenler ve yapılışta)
		var risky := RegEx.create_from_string("(?i)ateş|kibrit|mum\\b|çakmak|sıcak su|kaynar|ocak|fırın|bıçak|makas|cam bardak|fire|match|candle|lighter|hot water|boiling|stove|oven|knife|scissors|glass cup")
		if e.id == "colors":   # desen gerçekten yakalıyor mu
			check(risky.search("Bir mum yakın, makasla kesin") != null and risky.search("Add HOT WATER") != null, "deney güvenlik deseni çalışıyor")
		for lang in ["tr", "en"]:
			for part in ["need", "do"]:
				var txt: String = full.strings[lang].get("exp.%s.%s" % [e.id, part], "")
				var m := risky.search(txt)
				check(m == null, "deney güvenli: [%s] %s.%s içinde '%s'" % [lang, e.id, part, m.get_string() if m else ""])
	full.free()
	# Yüklenen her deneyin kilidi oyunda var olan bir öğe
	for e in GameData.experiments:
		check(e.unlock == "" or GameData.has_item(e.unlock), "yüklenen deneyin kilidi oyunda: %s" % e.id)
	# Açılma: yeni kayıtta yalnız kilitsizler açık
	SaveManager.data = SaveManager.default_data()
	var open := GameData.experiments.filter(func(e): return ParentZoneScreen.experiment_unlocked(e))
	check(open.size() == 1 and open[0].id == "colors", "yeni kayıtta yalnız renk deneyi açık")
	SaveManager.discover("ice")
	check(ParentZoneScreen.experiment_unlocked({"unlock": "ice"}), "buz keşfedilince buz deneyi açılır")
	# Paketin temel öğesine bağlı deney (Fosil İzi) paket alınınca açılır
	var owned_before: Array = SaveManager.device.owned_packs_cache.duplicate()
	SaveManager.device.owned_packs_cache = []
	check(not ParentZoneScreen.experiment_unlocked({"unlock": "fossil"}), "Dinozor alınmadan fosil deneyi kapalı")
	SaveManager.device.owned_packs_cache = ["pack_dino"]
	check(ParentZoneScreen.experiment_unlocked({"unlock": "fossil"}), "Dinozor alınınca fosil deneyi açık")
	SaveManager.device.owned_packs_cache = owned_before
	SaveManager.data = SaveManager.default_data()


func test_safe_insets() -> void:
	# 2400x1080 telefon, solda 100 px çentik; sahne 1600x720 (expand)
	var ins := Main.safe_insets(Rect2i(100, 0, 2300, 1080), Vector2i(2400, 1080), Vector2(1600, 720))
	check(is_equal_approx(ins.left, 100.0 * 1600.0 / 2400.0) and ins.right == 0.0 and ins.top == 0.0, "çentik sol kenara dönüştürüldü")
	var none := Main.safe_insets(Rect2i(0, 0, 2400, 1080), Vector2i(2400, 1080), Vector2(1600, 720))
	check(none.left == 0.0 and none.right == 0.0 and none.bottom == 0.0, "çentiksiz ekranda boşluk yok")
	var bad := Main.safe_insets(Rect2i(900, 0, 600, 1080), Vector2i(2400, 1080), Vector2(1600, 720))
	check(bad.left <= 1600 * 0.08 + 0.01, "hatalı güvenli alan değeri sınırlandı")
	var zero := Main.safe_insets(Rect2i(), Vector2i(2400, 1080), Vector2(1600, 720))
	check(zero.left == 0.0, "boş güvenli alan yok sayılır")


func test_playtime_big_delta() -> void:
	SaveManager.data = SaveManager.default_data()
	var was := Settings.tracking_enabled
	Settings.tracking_enabled = true
	Settings._focused = true
	var before := Settings.played_today_sec()
	Settings._process(600.0)  # 10 dk arka planda kalıp dönen ilk kare
	check(Settings.played_today_sec() - before <= 1.01, "arka plan süresi oyun süresine sayılmaz")
	check(Settings.played_today_sec() - before > 0.5, "o kare yine de en çok 1 sn sayılır")
	Settings.tracking_enabled = was
	Settings._accum = 0.0
	SaveManager.data = SaveManager.default_data()


func test_plural_one() -> void:
	check(Loc.f("ui.report_week", {"n": 1}, "en") == "1 new discovery this week", "İngilizce tekil")
	check(Loc.f("ui.report_week", {"n": 3}, "en") == "3 new discoveries this week", "İngilizce çoğul")
	check(Loc.f("ui.report_week", {"n": 1}, "tr") == "Bu hafta 1 yeni keşif", "Türkçe tekil")
	check(Loc.f("ui.report_week", {"n": 11}, "en").begins_with("11 new discoveries"), "11 çoğul kalır")


func test_voiced_lines_listed() -> void:
	# Kodda seslendirilen her "ui.*" repliği kayıt listesinde (tools/AssetList VOICE_LINES) olmalı.
	var listed: Array = load("res://tools/AssetList.gd").VOICE_LINES
	var re := RegEx.create_from_string(r"Audio\.say(?:_seq|_after)?\(([^\n]*)\)")
	var key_re := RegEx.create_from_string(r'"(ui\.[a-z_]+)"')
	var found := 0
	for path in _script_files("res://scripts"):
		var src := FileAccess.get_file_as_string(path)
		for m in re.search_all(src):
			for k in key_re.search_all(m.get_string(1)):
				found += 1
				check(listed.has(k.get_string(1)), "seslendirilen replik kayıt listesinde: %s (%s)" % [k.get_string(1), path.get_file()])
	check(found >= 15, "seslendirme çağrıları bulundu (%d)" % found)
	# Ters yön: listedeki her ui.* repliği kodda bir yerde seslendiriliyor (boşuna kayıt yok)
	var all_src := ""
	for path in _script_files("res://scripts"):
		all_src += FileAccess.get_file_as_string(path)
	for k in listed:
		if String(k).begins_with("ui."):
			check(all_src.contains("Audio.say(\"%s\")" % k) or all_src.contains("Audio.say_after(\"%s\")" % k) or all_src.contains("\"%s\"]" % k) or all_src.contains("[\"%s\"" % k),
					"kayıt listesindeki replik kodda seslendiriliyor: %s" % k)
	# say_seq günlüğe sırayla düşer
	Audio.said_log.clear()
	Audio.say_seq(["ui.discover", "rainbow"])
	check(Audio.said_log == ["ui.discover", "rainbow"], "say_seq sırayla söyler")


func _script_files(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_script_files(dir.path_join(d)))
	return out


func test_orders_prefer_lab() -> void:
	# Ev'in çoğu ve Uzay'ın temeli biliniyor: Uzay laboratuvarında Uzay siparişi gelmeli.
	var owned := ["home", "color", "space"]
	var disc: Array = []
	for id in GameData.discoverable_in_pack("home"):
		disc.append(id)
	var rng := RandomNumberGenerator.new()
	var base := GameData.base_items(owned)
	var space_hits := 0
	var home_hits := 0
	for i in 20:
		rng.seed = i
		var o := OrderManager.pick(GameData.orders, ["o_rabbit_rain"], disc, base, GameData.recipes, GameData.items, owned, rng, "", "space")
		if not o.is_empty() and GameData.pack_of(o.wants) == "space":
			space_hits += 1
		rng.seed = i
		var h := OrderManager.pick(GameData.orders, ["o_rabbit_rain"], disc, base, GameData.recipes, GameData.items, owned, rng, "", "home")
		if not h.is_empty() and GameData.pack_of(h.wants) == "home":
			home_hits += 1
	check(space_hits == 20, "Uzay laboratuvarında Uzay siparişi öncelikli (%d/20)" % space_hits)
	check(home_hits == 20 or home_hits == 0, "Ev'de uygun Ev siparişi varsa hep o (%d/20)" % home_hits)
	# Tercih edilen pakette uygun sipariş yoksa diğerleri gelir
	var any := OrderManager.pick(GameData.orders, ["o_rabbit_rain"], disc, base, GameData.recipes, GameData.items, owned, rng, "", "dino")
	check(not any.is_empty(), "tercih edilen pakette sipariş yoksa yine de sipariş gelir")


func test_icon_silhouette() -> void:
	# Renkli emojiye çizim rengi uygulanmaz: gölge, emojiyi çizen düğümün modulate'i ile yapılmalı.
	var ic := ItemIcon.make("rain", 100, true)
	add_child(ic)
	var glyph: CanvasItem = ic._glyph if ic._glyph else ic._tex
	check(glyph != null and glyph.modulate == ItemIcon.SILHOUETTE, "gölge simgede emoji karartılır")
	ic.silhouette = false
	check(glyph.modulate == Color.WHITE, "gölge kalkınca emoji renkli")
	ic.queue_free()


func test_emoji_warmer() -> void:
	# Emoji yazı tipi sabit boylu: her punto tek önbelleği paylaşır, ısıtıcı her emojiyi bir kez çizer (karar #77).
	var f := UI.emoji_font() as FontFile
	check(f != null and f.fixed_size == UI.EMOJI_STRIKE_PX and f.fixed_size_scale_mode == TextServer.FIXED_SIZE_SCALE_ENABLED,
			"emoji yazı tipi sabit boylu ve ölçeklenir")
	var jobs := EmojiWarmer.build_jobs(["water", "water", "fire"])
	check(jobs.size() == 2, "aynı emoji iki kez ısıtılmaz")
	# Yalnız ücretsiz ve sahip olunan laboratuvarların öğeleri ısıtılır
	var saved: Array = SaveManager.device.owned_packs_cache.duplicate()
	SaveManager.device.owned_packs_cache = []
	var ids := EmojiWarmer.owned_item_ids()
	check(ids.has("water") and not ids.any(func(id): return GameData.items[id].pack == "space"), "alınmamış paketin emojileri ısıtılmaz")
	SaveManager.device.owned_packs_cache = ["pack_all"]
	check(EmojiWarmer.owned_item_ids().size() == GameData.item_ids.size(), "Sonsuz Kazan'la bütün emojiler ısıtılır")
	SaveManager.device.owned_packs_cache = saved


func _files_with_ext(dir: String, ext: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_files_with_ext(dir.path_join(d), ext))
	return out


func test_emoji_font_covers_content() -> void:
	# Gömülü emoji yazı tipi tools/subset_emoji.py ile oyunda geçen karakterlere indirildi.
	# Yeni içerik yeni bir emoji getirdiyse araç yeniden çalıştırılmalı; yoksa cihazda kutu (□) görünür.
	var emoji := UI.emoji_font()
	var text_font := ThemeDB.fallback_font
	check(emoji != null, "emoji yazı tipi yüklendi")
	if emoji == null:
		return
	var files: Array[String] = []
	for pair in [["res://data", ".csv"], ["res://scripts", ".gd"], ["res://scenes", ".tscn"]]:
		files.append_array(_files_with_ext(pair[0], pair[1]))
	var full := FontFile.new()
	var full_ok := full.load_dynamic_font("res://art/fonts/source/NotoColorEmoji.ttf") == OK
	check(full_ok, "tam emoji yazı tipi (kaynak) okunabildi")
	# Gömülü yazı tiplerinde olmayan semboller cihazın sistem yazı tipinden gelir; web'de sistem yazı tipi yok,
	# kutu görünür (Web deneme sürümünde ⌫ böyle bulundu). Yalnız sahte mağazanın ₺ fiyatı (gerçek fiyatı mağaza verir).
	const SYSTEM_SYMBOLS := "₺"
	var missing := {}
	var unknown := {}
	var n := 0
	for path in files:
		var s := FileAccess.get_file_as_string(path)
		for i in s.length():
			var c := s.unicode_at(i)
			if c <= 0x7F or c == 0x200D or c == 0xFE0F:
				continue
			n += 1
			if emoji.has_char(c) or text_font.has_char(c):
				continue
			if full_ok and full.has_char(c):
				missing[String.chr(c)] = path.get_file()
			elif not SYSTEM_SYMBOLS.contains(String.chr(c)):
				unknown[String.chr(c)] = path.get_file()
	check(n > 500, "taranan özel karakter sayısı makul (%d)" % n)
	check(missing.is_empty(), "oyundaki her emoji alt kümede var (eksik: %s) — python tools/subset_emoji.py" % [missing])
	check(unknown.is_empty(), "yazı tiplerinde olmayan yeni sembol yok (%s); emoji kullanın ya da listeye ekleyin" % [unknown])
	var size := FileAccess.get_file_as_bytes(UI.EMOJI_FONT_PATH).size()
	check(size < 2 * 1024 * 1024, "emoji yazı tipi alt kümesi küçük (%d KB)" % (size / 1024))
	check(not ResourceLoader.exists("res://art/fonts/source/NotoColorEmoji.ttf"), "tam yazı tipi içe aktarılmaz (pakete girmez)")


func test_device_file_recovery() -> void:
	var prev_dev: Dictionary = SaveManager.device.duplicate(true)
	var prev_data: Dictionary = SaveManager.data.duplicate(true)
	var prev_path := SaveManager.path
	SaveManager.use_test_storage("recovery")
	# 1) Bozuk device.json -> yedekten dön (iki profil ve satın alım korunur)
	SaveManager.load_device()
	SaveManager.add_profile("🐼")
	SaveManager.device.owned_packs_cache = ["pack_space"]
	SaveManager.save_device()
	SaveManager.save_device()   # önceki sağlam hâl .bak olur
	check(FileAccess.file_exists(SaveManager.device_path + ".bak"), "cihaz dosyası yedeği oluşur")
	var f := FileAccess.open(SaveManager.device_path, FileAccess.WRITE)
	f.store_string("{yarım kal")
	f.close()
	SaveManager.load_device()
	check(SaveManager.profiles().size() == 2 and SaveManager.device.owned_packs_cache.has("pack_space"),
			"bozuk cihaz dosyasında profiller ve satın alımlar yedekten döner")
	# 2) Cihaz dosyası ve yedeği tamamen kayıp -> diskteki çocuk kayıtlarından profil listesi
	DirAccess.remove_absolute(SaveManager.device_path)
	DirAccess.remove_absolute(SaveManager.device_path + ".bak")
	SaveManager.load_device()
	check(SaveManager.profiles().size() == 2 and not SaveManager.profile("p2").is_empty(),
			"cihaz dosyası kaybolunca ikinci çocuğun profili diskten geri kurulur")
	check(SaveManager.profile("p2").get("avatar", "") == "🐼", "geri kurulan profilin avatarı korunur")
	# 3) Doğrulanamayan yazım sağlam dosyanın yerine geçmez
	var p := "user://recovery_probe.json"
	check(SaveManager.write_json_safely(p, {"a": 1}), "güvenli yazım başarılı")
	check(SaveManager.write_json_safely(p, {"a": 2}), "ikinci güvenli yazım başarılı")
	check(int(SaveManager.read_json_with_backup(p).a) == 2 and int(SaveManager._read_json(p + ".bak").a) == 1, "yeni dosya + önceki yedek")
	check(not FileAccess.file_exists(p + ".tmp"), "geçici dosya kalmaz")
	for x in [p, p + ".bak"]:
		DirAccess.remove_absolute(x)
	SaveManager.cleanup_test_storage()
	SaveManager.use_test_storage("unit_test")
	SaveManager.device = prev_dev
	SaveManager.data = prev_data
	SaveManager.path = prev_path


func test_pack_ingredients() -> void:
	var u := LabScreen.pack_ingredients("space")
	check(u.has("earth") and u.has("stone") and u.has("metal"), "Uzay tariflerinin Ev malzemeleri bulunur")
	check(not u.has("snowman") and not u.has("honey"), "Uzay'da kullanılmayan Ev öğeleri yardımcı sayılmaz")
	check(u.size() < GameData.discoverable_in_pack("home").size() / 2, "yardımcılar Ev öğelerinin azınlığı (%d)" % u.size())
	# Raf sırası: paket öğesi, sonra paketin başlangıç öğesiyle (Fosil) doğrudan tarif verenler, sonra diğer yardımcılar, sonra kalanlar
	var st := LabScreen.pack_starters("dino")
	check(st.has("stone") and st.has("sand") and st.has("mud") and not st.has("fossil") and not st.has("water"), "Fosil'in tarif ortakları başlangıç yardımcısı")
	var order := LabScreen.pack_shelf_order(["water", "honey", "stone", "fire", "fossil", "volcano", "sand"], "dino")
	check(order[0] == "fossil", "rafta önce paket öğesi (%s)" % [order])
	check(order.slice(1, 3) == ["stone", "sand"], "sonra Fosil'le tarif verenler, kendi sıralarıyla (%s)" % [order])
	check(order.find("volcano") < order.find("honey") and order.find("water") < order.find("honey"), "sonra diğer yardımcılar, en sonda işe yaramayanlar (%s)" % [order])
	check(order.size() == 7, "hiçbir öğe gizlenmez")


func test_music_tracks() -> void:
	# Yayındaki her laboratuvarın ve Renk Kazanı'nın müziği var (gerçek ya da yer tutucu); varlık listesi taslaklar dahil hepsini sayar.
	var tracks := preload("res://tools/AssetList.gd").music_tracks(GameData.pack_ids)
	check(tracks.has("lab_dino") and tracks.has("lab_space") and tracks.has("color"), "varlık listesi paket müziklerini sayar %s" % [tracks])
	var released := GameData.pack_ids.filter(func(p): return GameData.packs[p].status != "soon")
	for t in preload("res://tools/AssetList.gd").music_tracks(released):
		check(MusicSynth.has_track(t) or Audio.find_audio("res://audio/music/" + t) != "", "yayındaki paketin müziği var: %s" % t)


func test_ocean_pack() -> void:
	# Okyanus Laboratuvarı yayında (karar #66; içerik docs/proposals/okyanus-laboratuvari.md).
	check(GameData.packs.has("ocean") and GameData.packs.ocean.status == "paid" and Store.product_for_pack("ocean") == "pack_ocean",
		"Okyanus ücretli paket olarak yüklü (pack_ocean)")
	check(GameData.lab_packs().has("ocean") and not GameData.is_free_pack("ocean"), "Okyanus laboratuvar listesinde, ücretsiz değil")
	var n: int = GameData.discoverable_in_pack("ocean").size()
	check(n == 45, "Okyanus 45 keşif (%d)" % n)
	print("  Okyanus: %d keşif" % n)
	# Deneme tarifleri Ev malzemeleriyle, paket alınmadan da yapılır (merak kapısı)
	for pair in [["sea", "spider", "octopus"], ["fish", "air", "dolphin"], ["sea", "sun", "salt"]]:
		var r := RecipeResolver.resolve(pair[0], pair[1], GameData.recipes, GameData.items, [])
		check(r.status == RecipeResolver.Status.OK and r.result == pair[2], "deneme tarifi açık: %s + %s = %s" % pair)
	var locked := RecipeResolver.resolve("underwater", "stone", GameData.recipes, GameData.items, [])
	check(locked.status == RecipeResolver.Status.LOCKED and locked.pack == "ocean", "Okyanus alınmadan deniz altı + taş kilitli")
	var ok := RecipeResolver.resolve("underwater", "stone", GameData.recipes, GameData.items, ["ocean"])
	check(ok.status == RecipeResolver.Status.OK and ok.result == "coral", "Okyanus ile deniz altı + taş = mercan")
	# Can Simidi iki dilde de anlaşılır tarifle (Türkçe "simit" kelime oyunu İngilizcede anlamsızdı)
	var ring := RecipeResolver.resolve("ship", "air", GameData.recipes, GameData.items, ["ocean"])
	check(ring.status == RecipeResolver.Status.OK and ring.result == "lifebuoy", "gemi + hava = can simidi")
	check(RecipeResolver.resolve("ship", "bread", GameData.recipes, GameData.items, ["ocean"]).status != RecipeResolver.Status.OK,
		"gemi + ekmek artık tarif değil")
	# Yayında eksik kalmasın: müzik, deney kartı, paket şapkası, en az iki sipariş veren müşteri, tanıtım metni
	check(MusicSynth.has_track("lab_ocean"), "Okyanus müziği var")
	check(GameData.experiments.any(func(e): return e.unlock == "salt"), "tuza bağlı deney kartı (Yüzen Yumurta)")
	check(GameData.wardrobe.any(func(h): return h.pack == "ocean"), "Okyanus şapkası")
	for l in ["tr", "en"]:
		check(Loc.has_key("learn.ocean", l) and Loc.has_key("pack.ocean", l), "Okyanus paket adı ve öğrenme metni (%s)" % l)
	var by_customer := {}
	for o in GameData.orders:
		if GameData.items[o.wants].pack == "ocean":
			by_customer[o.customer] = by_customer.get(o.customer, 0) + 1
	check(by_customer.size() >= 2 and by_customer.values().min() >= 5, "Okyanus siparişleri iki müşteride (%s)" % [by_customer])


func test_bakery_pack() -> void:
	_check_released_pack("bakery", "Tatlı Mutfağı",
		[["snow", "honey", "ice_cream"], ["egg", "wheat", "pancakes"], ["flower", "garden", "strawberry"]],
		["sugar", "fire", "caramel"], "chocolate")


func test_winter_pack() -> void:
	_check_released_pack("winter", "Kış Laboratuvarı",
		[["bird", "ice", "penguin"], ["snow", "wood", "sled"], ["ice", "metal", "ice_skate"]],
		["winter", "frog", "hibernation"], "wool")


func test_forest_pack() -> void:
	_check_released_pack("forest", "Sihirli Orman",
		[["forest", "rain", "mushroom"], ["butterfly", "egg", "caterpillar"], ["tree", "cold", "autumn_leaves"]],
		["magic", "frog", "frog_prince"], "potion")


## Yayındaki bir laboratuvar paketi eksiksiz mi (karar #70; içerik docs/proposals/<paket>.md): ücretli ürün, 45 keşif,
## paket alınmadan da açık deneme tarifleri, paket kilidi, yalnız Ev ve kendi malzemeleri, müzik, deney kartı, şapka,
## iki müşteriye dağılan siparişler, iki dilde paket adı ve öğrenme metni.
func _check_released_pack(p: String, label: String, trials: Array, locked_pair: Array, experiment_unlock: String) -> void:
	check(GameData.packs.has(p) and GameData.packs[p].status == "paid" and Store.product_for_pack(p) == "pack_" + p,
		"%s ücretli paket olarak yüklü (pack_%s)" % [label, p])
	check(GameData.lab_packs().has(p) and not GameData.is_free_pack(p), "%s laboratuvar listesinde, ücretsiz değil" % label)
	var n: int = GameData.discoverable_in_pack(p).size()
	check(n == 45, "%s 45 keşif (%d)" % [label, n])
	print("  %s: %d keşif" % [label, n])
	# Deneme tarifleri Ev malzemeleriyle, paket alınmadan da yapılır (merak kapısı)
	for pair in trials:
		var r := RecipeResolver.resolve(pair[0], pair[1], GameData.recipes, GameData.items, [])
		check(r.status == RecipeResolver.Status.OK and r.result == pair[2], "deneme tarifi açık: %s + %s = %s" % pair)
	var locked := RecipeResolver.resolve(locked_pair[0], locked_pair[1], GameData.recipes, GameData.items, [])
	check(locked.status == RecipeResolver.Status.LOCKED and locked.pack == p,
		"%s alınmadan %s + %s kilitli" % [label, locked_pair[0], locked_pair[1]])
	var ok := RecipeResolver.resolve(locked_pair[0], locked_pair[1], GameData.recipes, GameData.items, [p])
	check(ok.status == RecipeResolver.Status.OK and ok.result == locked_pair[2], "%s ile %s + %s = %s" % ([label] + locked_pair))
	# Paketler birbirine bağlı değil: her tarif yalnız Ev ve kendi malzemesini kullanır (tek paketi alan çocuk bitirebilir)
	var foreign: Array = []
	for r in GameData.recipes.values():
		if GameData.items[r.result].pack == p:
			for x in [r.a, r.b]:
				if not GameData.items[x].pack in ["home", p]:
					foreign.append("%s+%s" % [r.a, r.b])
	check(foreign.is_empty(), "%s tarifleri yalnız Ev ve kendi malzemesiyle %s" % [label, foreign])
	check(MusicSynth.has_track("lab_" + p), "%s müziği var" % label)
	check(GameData.experiments.any(func(e): return e.unlock == experiment_unlock), "%s öğesine bağlı deney kartı" % experiment_unlock)
	check(GameData.wardrobe.any(func(h): return h.pack == p), "%s şapkası" % label)
	for l in ["tr", "en"]:
		check(Loc.has_key("learn." + p, l) and Loc.has_key("pack." + p, l), "%s paket adı ve öğrenme metni (%s)" % [label, l])
	var by_customer := {}
	for o in GameData.orders:
		if GameData.items[o.wants].pack == p:
			by_customer[o.customer] = by_customer.get(o.customer, 0) + 1
	check(by_customer.size() >= 2 and by_customer.values().min() >= 5, "%s siparişleri iki müşteride (%s)" % [label, by_customer])


func test_voice_docs_current() -> void:
	# docs/voice_*.tsv (AssetList üretir; taslak paketler dahil) ve docs/RECORDING.md'deki kayıt sayısı
	# (yalnız yayındaki içerik) güncel olmalı. İçerik değişince: godot --headless --path . res://tools/AssetList.tscn,
	# sonra RECORDING.md'deki sayılar.
	var full: Node = load("res://scripts/autoload/GameData.gd").new()
	full.include_unreleased = true
	full.load_all(GameData.DATA_DIR)
	var n_all := _voice_line_count(full)
	full.free()
	var n_released := _voice_line_count(GameData)
	for l in ["tr", "en"]:
		var rows := FileAccess.get_file_as_string("res://docs/voice_%s.tsv" % l).strip_edges().split("\n").size() - 1
		check(rows == n_all, "docs/voice_%s.tsv güncel (%d kayıt, içerik %d)" % [l, rows, n_all])
	var rec := FileAccess.get_file_as_string("res://docs/RECORDING.md")
	check(rec.contains("**%d kayıt**" % n_released), "RECORDING.md dil başına %d kayıt diyor (yayındaki içerik)" % n_released)


## AssetList'in seslendirme listesine yazdığı satır sayısı (dil başına): öğe adı + bilgi kartı + replikler + siparişler.
func _voice_line_count(gd: Node) -> int:
	var n: int = load("res://tools/AssetList.gd").VOICE_LINES.size() + gd.orders.size()
	for id in gd.item_ids:
		n += 2 if Loc.fact(id, "tr") != "" else 1
	return n


func test_pack_recipes_use_pack_item() -> void:
	# Paket öğesi (deneme öğeleri hariç) yalnız Ev öğeleriyle yapılamamalı: yoksa paketi almamış çocuk
	# Ev Laboratuvarı'nda doğal denemelerde sürekli kilitli tarife (satış kapısına) çarpar.
	var full: Node = load("res://scripts/autoload/GameData.gd").new()
	full.include_unreleased = true
	full.load_all(GameData.DATA_DIR)
	var bad: Array = []
	for r in full.recipes.values():
		var res: Dictionary = full.items[r.result]
		if full.is_free_pack(res.pack) or res.trial:
			continue
		if full.is_free_pack(full.items[r.a].pack) and full.is_free_pack(full.items[r.b].pack):
			bad.append("%s+%s->%s" % [r.a, r.b, r.result])
	check(bad.is_empty(), "paket tarifleri en az bir paket öğesi ister (deneme öğeleri hariç) %s" % [bad])
	full.free()


func test_bubble_icons_replaced() -> void:
	# Art arda iki ikonlu balon: eski ikonlar hemen çıkar, balon genişlemez
	var b := SpeechBubble.new()
	add_child(b)
	b.say("Hmm", 0.0, ["water", "+", "fire"])
	var w1 := b.size.x
	b.say("Hmm", 0.0, ["water", "+", "fire"])
	check(b._icons.get_child_count() == 3, "balonda yalnız yeni ikonlar var (%d)" % b._icons.get_child_count())
	check(absf(b.size.x - w1) < 1.0, "ikinci ikonlu balon genişlemedi (%d -> %d)" % [w1, b.size.x])
	b.queue_free()


func test_used_keys_translated() -> void:
	# Kodda sabit yazılmış her metin anahtarı (Loc.t/f, Audio.say, balon) iki dilde de var.
	# Önek ile kurulanlar ("item." + id gibi) bu taramaya girmez; onları test_content_valid denetler.
	var re := RegEx.create_from_string(r'(?:Loc\.[tf]|Audio\.say(?:_after)?|\.say)\("([a-z_]+\.[a-z_0-9.]*[a-z0-9])"')
	var found := 0
	for path in _script_files("res://scripts") + _script_files("res://tools"):
		var src := FileAccess.get_file_as_string(path)
		for m in re.search_all(src):
			var k := m.get_string(1)
			found += 1
			for l in ["tr", "en"]:
				check(Loc.has_key(k, l), "metin anahtarı %s dilinde var: %s (%s)" % [l, k, path.get_file()])
	check(found >= 50, "metin anahtarı kullanımları bulundu (%d)" % found)


func test_music_loops_and_wav() -> void:
	# Dosyadan gelen müzik döngüsüz içe aktarılmış olsa da bitince baştan çalar (laboratuvar sessiz kalmaz).
	var short := AudioStreamWAV.new()
	short.format = AudioStreamWAV.FORMAT_8_BITS
	short.mix_rate = 8000
	short.data = PackedByteArray([128, 128, 128, 128])
	var saved_track: String = Audio._music_track
	var saved_stream: AudioStream = Audio._music.stream
	Audio._music_track = "deneme_parca"
	Audio._music.stream = short
	Audio._music.stop()
	Audio._on_music_finished()
	check(Audio._music.playing, "biten müzik baştan çalar")
	Audio._music.stop()
	Audio._music_track = ""
	Audio._on_music_finished()
	check(not Audio._music.playing, "müzik kapatılmışsa yeniden başlamaz")
	Audio._music_track = saved_track
	Audio._music.stream = saved_stream
	# Ses dosyası arama: yoksa boş; .ogg ve .wav ikisi de aranır
	check(Audio.find_audio("res://audio/voice/tr/yok_boyle_bir_kayit") == "", "olmayan kayıt bulunmaz")
	check(Audio.AUDIO_EXTS == ["ogg", "wav"], "önce .ogg, sonra .wav")


func test_asset_filenames_known() -> void:
	# Gelen çizim/ses dosyalarının adı bilinen bir şeye karşılık gelmeli: yazım hatalı dosya (ör. rainbw.png)
	# sessizce yok sayılır ve emoji/cihaz sesi kalır. Klasörler henüz yoksa test boş geçer.
	var full: Node = load("res://scripts/autoload/GameData.gd").new()
	full.include_unreleased = true
	full.load_all(GameData.DATA_DIR)
	var bad: Array = []
	for f in _asset_names("res://art/items"):
		if not full.items.has(f):
			bad.append("art/items/" + f)
	for f in _asset_names("res://art/customers"):
		if not full.customers.has(f):
			bad.append("art/customers/" + f)
	for f in _asset_names("res://art/hats"):
		if full.hat(f).is_empty():
			bad.append("art/hats/" + f)
	var themes := preload("res://tools/AssetList.gd").background_themes(full.pack_ids)
	for f in _asset_names("res://art/backgrounds"):
		if not themes.has(f):
			bad.append("art/backgrounds/" + f)
	for lang in ["tr", "en"]:
		for f in _asset_names("res://audio/voice/" + lang):
			if not (full.items.has(f) or full.strings[lang].has(f)):
				bad.append("audio/voice/%s/%s" % [lang, f])
	for f in _asset_names("res://audio/sfx"):
		if not Audio._sfx.has(f):
			bad.append("audio/sfx/" + f)
	var tracks := preload("res://tools/AssetList.gd").music_tracks(full.pack_ids)
	for f in _asset_names("res://audio/music"):
		if not tracks.has(f):
			bad.append("audio/music/" + f)
	check(bad.is_empty(), "varlık dosya adları bilinen öğe/metin/efekt/parça %s" % [bad])
	full.free()
	# Öğe değişince ikon yeniden kurulur (çizimi olan ve olmayan öğe yan yana olabilir)
	var ic := ItemIcon.make("water", 64)
	add_child(ic)
	ic.set_item("fire")
	check(ic.item_id == "fire" and ic._glyph != null and ic._glyph.text == GameData.icon("fire"), "set_item ikonu değiştirir")
	ic.queue_free()


func test_art_hooks() -> void:
	# Müşteri, şapka ve arka plan çizimleri: dosya varsa emoji etiketi resme döner, yoksa emoji kalır.
	# Var olan içe aktarılmış bir PNG (uygulama simgesi) gerçek bir çizim yerine kullanılır.
	check(UI.art("icon", "icon_square_ios") != null and UI.art("hats", "yok_boyle_sapka") == null and UI.art("hats", "") == null,
		"UI.art yalnız içe aktarılmış dosyayı bulur")
	var box := VBoxContainer.new()
	add_child(box)
	var l := UI.emoji_label("🎩", 70)
	box.add_child(l)
	var h_emoji := l.get_combined_minimum_size().y
	UI.set_art(l, "icon", "icon_square_ios", "🎩")
	var pic: TextureRect = l.get_node_or_null("Art")
	check(l.text == "" and pic != null and pic.visible and pic.texture != null, "çizim varsa emoji yerine resim")
	check(l.get_combined_minimum_size().y >= h_emoji, "kapsayıcıdaki etiket resimle küçülmez")
	UI.set_art(l, "hats", "yok_boyle_sapka", "👑")
	check(l.text == "👑" and not pic.visible, "çizim yoksa emoji geri gelir")
	box.queue_free()
	# Fokurdi şapkası id ile: emoji wardrobe.csv'den
	var f := Fokurdi.new()
	add_child(f)
	var hat: Dictionary = GameData.wardrobe[0]
	f.hat_id = hat.id
	check(f._hat.text == hat.icon, "Fokurdi.hat_id şapkanın emojisini giydirir")
	f.hat_id = ""
	check(f._hat.text == "", "şapkasız Fokurdi")
	f.queue_free()
	# Arka plan: çizim ekranı doldurur, oran korunur, kenarlar eşit kırpılır
	var r := Background.cover_rect(Vector2(2560, 1440), Vector2(1280, 960))
	check(r.size.y == 960.0 and is_equal_approx(r.size.x, 1706.6667) and is_equal_approx(r.position.x, -213.3333) and r.position.y == 0.0,
		"4:3 ekranda yanlar kırpılır %s" % [r])
	r = Background.cover_rect(Vector2(2560, 1440), Vector2(1560, 720))
	check(r.size.x == 1560.0 and r.position.x == 0.0 and r.position.y < 0.0 and is_equal_approx(r.position.y * 2.0 + r.size.y, 720.0),
		"geniş telefonda üst ve alt eşit kırpılır %s" % [r])


## Klasördeki varlık adları (uzantısız; .import ve .uid atlanır). Klasör yoksa boş.
func _asset_names(dir_path: String) -> Array:
	var out: Array = []
	var d := DirAccess.open(dir_path)
	if d == null:
		return out
	for f in d.get_files():
		if f.ends_with(".import") or f.ends_with(".uid"):
			continue
		out.append(f.get_basename())
	return out


func test_build_dir_not_exported() -> void:
	# build/ (web derlemesi, PDF ve mağaza görseli HTML'leri) projeye girmez: Godot taramaz (.gdignore) ve
	# hiçbir ön ayar paketlemez. Yoksa önceki derlemenin PNG'leri sonraki paketin içine giriyordu.
	check(FileAccess.file_exists("res://build/.gdignore"), "build/.gdignore var")
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "export_presets.cfg okunur")
	for s in cfg.get_sections():
		if s.ends_with(".options"):
			continue
		var ex := str(cfg.get_value(s, "exclude_filter", "")).split(",", false)
		check(ex.has("build/*") and ex.has("tests/*") and ex.has("tools/*"), "%s ön ayarı build/, tests/, tools/ dışarıda (%s)" % [s, ex])


func test_placeholders_match() -> void:
	# Her metinde iki dilin {yer tutucuları} aynı: eksikse ekranda "{item}" görünür ya da bilgi kaybolur.
	var re := RegEx.create_from_string(r"\{([a-z_]+)\}")
	var bad: Array = []
	var full: Node = load("res://scripts/autoload/GameData.gd").new()
	full.include_unreleased = true
	full.load_all(GameData.DATA_DIR)
	for k in full.strings["tr"]:
		var sets := []
		for l in ["tr", "en"]:
			var names := {}
			for m in re.search_all(String(full.strings[l].get(k, ""))):
				names[m.get_string(1)] = true
			var arr := names.keys()
			arr.sort()
			sets.append(arr)
		if sets[0] != sets[1]:
			bad.append("%s %s/%s" % [k, sets[0], sets[1]])
	check(bad.is_empty(), "yer tutucular iki dilde aynı %s" % [bad])
	full.free()


func test_voice_text() -> void:
	# Kayıt yokken cihaz sesinin okuyacağı metin
	check(Audio.voice_text("water", "tr") == "Su" and Audio.voice_text("water", "en") == "Water", "öğe adı okunur")
	check(Audio.voice_text("ui.thanks", "en") == "Thank you!", "replik okunur")
	check(Audio.voice_text("ui.locked_recipe", "tr") == "", "doldurulacak yeri olan metin okunmaz")
	check(Audio.voice_text("yok_boyle_bir_sey", "tr") == "", "bilinmeyen anahtar okunmaz")
	# Ses seçimi: cihazda kurulu ses ağ sesine yeğlenir; yalnız ağ sesi varsa o; hiç yoksa boş
	check(Audio.pick_voice(PackedStringArray(["tr-tr-x-mfm-network", "tr-tr-x-mfm-local"])) == "tr-tr-x-mfm-local", "kurulu ses yeğlenir")
	check(Audio.pick_voice(PackedStringArray(["tr-tr-x-mfm-network"])) == "tr-tr-x-mfm-network", "yalnız ağ sesi varsa o")
	check(Audio.pick_voice(PackedStringArray()) == "", "ses yoksa boş")
	# Geri çağrı gelmezse bekleme: kısa metinde birkaç saniye, uzun metinde de okuma süresini aşar ama sonsuz değil
	check(Audio.tts_timeout("Su") >= 3.0 and Audio.tts_timeout("Su") < 4.0, "kısa metin zaman aşımı")
	var long_text := Audio.voice_text("ui.lab_intro", "tr")
	check(long_text.length() > 20 and Audio.tts_timeout(long_text) > long_text.length() / 15.0 / Audio.TTS_RATE \
		and Audio.tts_timeout(long_text) < 120.0, "uzun metin zaman aşımı okuma süresinden uzun")
	# Kodda seslendirilen her sabit replik iki dilde de boş olmayan, emojisiz bir metne dönüşür
	var re := RegEx.create_from_string(r'Audio\.say(?:_after)?\("([a-z_]+\.[a-z_0-9.]*[a-z0-9])"')
	var keys := {}
	for path in _script_files("res://scripts"):
		for m in re.search_all(FileAccess.get_file_as_string(path)):
			keys[m.get_string(1)] = true
	for id in GameData.items:
		keys[id] = true
	for o in GameData.orders:
		keys["order." + String(o.id)] = true
	for d in ["R", "Y", "B", "W", "K"]:
		keys["drop." + d] = true
	var bad := []
	for k in keys:
		for l in ["tr", "en"]:
			var s := Audio.voice_text(k, l)
			var ok := s != ""
			for ch in s:
				if ch.unicode_at(0) >= 0x2190:
					ok = false
			if not ok:
				bad.append("%s/%s" % [l, k])
	check(bad.is_empty() and keys.size() > 100, "seslendirilen %d anahtarın hepsi okunabilir %s" % [keys.size(), bad])


func test_licenses() -> void:
	# Godot (MIT) ve içindeki bileşenler, emoji yazı tipi (OFL), Play Billing ve iOS satın alma eklentileri (MIT) uygulamanın içinde
	var t := Licenses.text()
	check(t.length() > 50000, "lisans metni tam (%d karakter)" % t.length())
	for s in ["Copyright (c) 2014-present Godot Engine contributors", "The FreeType Project", "Open Sans font",
			"Noto Color Emoji", "SIL OPEN FONT LICENSE", "Google Play Billing", "License: Apache-2.0",
			ProjectSettings.get_setting("application/config/version")]:
		check(t.contains(s), "lisans metninde: %s" % s)
	var f := FileAccess.open("res://addons/GodotGooglePlayBilling/LICENSE", FileAccess.READ)
	check(f != null and f.get_as_text().strip_edges() == Licenses.PLAY_BILLING_LICENSE.strip_edges(),
			"Play Billing lisansı eklentinin dosyasıyla aynı")
	var fi := FileAccess.open("res://ios/plugins/ios-in-app-purchase/LICENSE", FileAccess.READ)
	check(fi != null and fi.get_as_text().strip_edges() == Licenses.IOS_IAP_LICENSE.strip_edges(),
			"iOS satın alma eklentisinin lisansı eklentinin dosyasıyla aynı")
	check(t.contains("Godot iOS plugin for In-App purchase"), "lisans metninde iOS satın alma eklentisi")
	check(Loc.has_key("ui.licenses", "tr") and Loc.has_key("ui.licenses", "en"), "lisans düğmesinin adı iki dilde")


func test_version_in_sync() -> void:
	# Sürüm tek yerde (project.godot); dışa aktarım ayarları onunla aynı olmalı.
	var v: String = ProjectSettings.get_setting("application/config/version", "")
	check(v != "", "project.godot'ta sürüm var")
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "export_presets.cfg okundu")
	var n := 0
	for s in cfg.get_sections():
		if not s.ends_with(".options"):
			continue
		for key in ["version/name", "application/short_version"]:
			if cfg.has_section_key(s, key):
				n += 1
				check(str(cfg.get_value(s, key)) == v, "%s %s = %s (project.godot: %s)" % [s, key, cfg.get_value(s, key), v])
	check(n >= 2, "Android ve iOS sürüm adları bulundu (%d)" % n)
	# Android'in iki dışa aktarımı (hızlı APK, Play AAB) aynı sürüm koduyla
	var codes := {}
	for s in cfg.get_sections():
		if s.ends_with(".options") and cfg.has_section_key(s, "version/code"):
			codes[str(cfg.get_value(s, "version/code"))] = true
	check(codes.size() == 1, "Android sürüm kodları aynı: %s" % codes.keys())
	# include_filter virgülden sonra boşluk kabul etmiyor (", x" deseni hiçbir dosyayla eşleşmez)
	for s in cfg.get_sections():
		if cfg.has_section_key(s, "include_filter"):
			var f := str(cfg.get_value(s, "include_filter"))
			check(not f.contains(", ") and f.contains("data/*.csv") and f.contains("art/fonts/OFL.txt"), "%s include_filter: %s" % [s, f])
	# iOS: Godot Info.plist'e kamera/mikrofon/fotoğraf açıklama anahtarlarını hep koyar; boş dize App Review riski
	var ios := ""
	for s in cfg.get_sections():
		if cfg.has_section_key(s, "application/bundle_identifier") and s.ends_with(".options"):
			ios = s
	check(ios != "", "iOS ön ayarı bulundu")
	for key in ["privacy/camera_usage_description", "privacy/microphone_usage_description", "privacy/photolibrary_usage_description"]:
		check(ios != "" and str(cfg.get_value(ios, key, "")).length() > 10, "iOS %s dolu" % key)
	# App Store'daki "Diller" satırı paketin yerelleştirmelerinden okunur. Oyun metinleri kendi tablosundan geldiği için
	# Godot yalnız en.lproj üretir; bu yüzden oyunun bütün dilleri Info.plist'e CFBundleLocalizations ile yazılır (karar #78).
	var plist := str(cfg.get_value(ios, "application/additional_plist_content", "")) if ios != "" else ""
	check(plist.contains("<key>CFBundleLocalizations</key>"), "iOS Info.plist'e dil listesi eklenir")
	for l in GameData.strings.keys():
		check(plist.contains("<string>%s</string>" % l), "iOS dil listesinde '%s' var" % l)
	# Gizlilik bildirimi (PrivacyInfo.xcprivacy) yalnız Fokurdi'ye uyan gerekçeleri söyler: dosya zamanı yalnız uygulama
	# klasöründe (C617.1), disk alanı yalnız yazmadan önce (E174.1). Godot'nun varsayılanı "kullanıcıya gösterme"yi de ekler.
	check(ios != "" and cfg.get_value(ios, "privacy/file_timestamp_access_reasons", 3) == 2, "iOS dosya zamanı gerekçesi yalnız C617.1")
	check(ios != "" and cfg.get_value(ios, "privacy/disk_space_access_reasons", 3) == 1, "iOS disk alanı gerekçesi yalnız E174.1")
	# iOS satın alma eklentisi (karar #76): kurulu, adı arka uçla aynı, ön ayarda etkin. Kapalı kalırsa iOS'ta satın alma
	# düğmeleri sessizce devre dışı kalır (yayın derlemesinde sahte mağaza yok).
	var gdip := ConfigFile.new()
	var dir := "res://ios/plugins/ios-in-app-purchase/"
	check(gdip.load(dir + "ios-in-app-purchase.gdip") == OK, "iOS satın alma eklentisi kurulu")
	var plugin_name := str(gdip.get_value("config", "name", ""))
	check(plugin_name == AppStoreBackend.SINGLETON, "eklenti adı arka uçla aynı (%s)" % plugin_name)
	check(ios != "" and cfg.get_value(ios, "plugins/" + plugin_name, false) == true, "iOS ön ayarında eklenti etkin")
	var binary := str(gdip.get_value("config", "binary", "")).get_basename()
	for build in ["debug", "release"]:
		check(FileAccess.file_exists("%s%s.%s.xcframework/ios-arm64/%s.a" % [dir, binary, build, binary]),
				"eklentinin %s kütüphanesi (iPhone/iPad arm64) var" % build)


## Uygulama simgeleri: Android uyarlanabilir katmanlar (ön/arka/tek renkli) ve iOS 1024 simgesi ön ayarda tanımlı;
## iOS simgesi alfa kanalsız (App Store ITMS-90717) ve SVG kaynağıyla güncel (tools/MakeIcons.gd).
func test_app_icons() -> void:
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "export_presets.cfg okunur")
	var android := 0
	var ios_icon := ""
	for s in cfg.get_sections():
		if not s.ends_with(".options"):
			continue
		if cfg.has_section_key(s, "package/unique_name"):
			android += 1
			for layer in ["foreground", "background", "monochrome"]:
				var p := str(cfg.get_value(s, "launcher_icons/adaptive_%s_432x432" % layer, ""))
				check(p != "" and FileAccess.file_exists(p), "%s Android simge katmanı %s: %s" % [s, layer, p])
			check(cfg.get_value(s, "user_data_backup/allow", false) == true, "%s kayıt Android yedeğine girer" % s)
			check(not str(cfg.get_value(s, "exclude_filter", "")).contains(", "), "%s exclude_filter virgülden sonra boşluksuz" % s)
			if cfg.get_value(s, "gradle_build/use_gradle_build", false):
				# Play AAB'si: 32-bit Android'li ucuz tabletler de görebilsin (Play her cihaza yalnız kendi mimarisini indirir)
				check(cfg.get_value(s, "architectures/armeabi-v7a", false) == true and cfg.get_value(s, "architectures/arm64-v8a", false) == true,
					"%s Play paketinde 32 ve 64-bit ARM" % s)
		if cfg.has_section_key(s, "application/bundle_identifier"):
			ios_icon = str(cfg.get_value(s, "icons/icon_1024x1024", ""))
			# Başlatma ekranı: ayarlanmazsa iOS açılışta Godot motoru logosunu gösterir
			for key in ["storyboard/custom_image@2x", "storyboard/custom_image@3x"]:
				var p := str(cfg.get_value(s, key, ""))
				check(p != "" and FileAccess.file_exists(p), "iOS başlatma ekranı görseli %s: %s" % [key, p])
			check(cfg.get_value(s, "storyboard/use_custom_bg_color", false) == true \
				and cfg.get_value(s, "storyboard/custom_bg_color", Color.BLACK) == ProjectSettings.get_setting("application/boot_splash/bg_color"), \
				"iOS başlatma ekranı rengi oyunun açılış rengiyle aynı")
	check(android == 2, "iki Android ön ayarı (%d)" % android)
	check(ios_icon.ends_with(".png") and FileAccess.file_exists(ios_icon), "iOS simgesi PNG: %s" % ios_icon)
	if not FileAccess.file_exists(ios_icon):
		return
	var b := FileAccess.get_file_as_bytes(ios_icon)
	# PNG IHDR: genişlik/yükseklik büyük-endian (16..23), renk tipi 25
	var be_w := (b[16] << 24) | (b[17] << 16) | (b[18] << 8) | b[19]
	var be_h := (b[20] << 24) | (b[21] << 16) | (b[22] << 8) | b[23]
	check(be_w == 1024 and be_h == 1024, "iOS simgesi 1024x1024 (%dx%d)" % [be_w, be_h])
	check(b[25] == 2, "iOS simgesi alfa kanalsız RGB (PNG renk tipi %d)" % b[25])
	var svg := Image.new()
	svg.load_svg_from_string(FileAccess.get_file_as_string("res://art/icon/icon_square.svg"), 1.0)
	svg.convert(Image.FORMAT_RGB8)
	var png := Image.new()
	png.load_png_from_buffer(b)
	png.convert(Image.FORMAT_RGB8)
	check(svg.get_data() == png.get_data(), "iOS simgesi SVG kaynağıyla güncel (değiştiyse: godot --headless -s res://tools/MakeIcons.gd)")


func test_record_discovery() -> void:
	# Keşfin kalıcı sonuçları kutlamayı beklemeden kaydedilir (çocuk araya başka ekrana geçse de kaybolmaz).
	var saved: Dictionary = SaveManager.data.duplicate(true)
	SaveManager.data = SaveManager.default_data()
	var lab := LabScreen.new()
	lab.lab_pack = "home"
	SaveManager.discover("mud")
	var rec := lab.record_discovery("mud")
	check(rec.step_before == 0 and SaveManager.tutorial_step() == 1, "ilk keşif (çamur) öğreticiyi hemen ilerletir")
	SaveManager.discover("steam")
	lab.record_discovery("steam")
	check(SaveManager.tutorial_step() == 2, "ikinci keşifte siparişler açılır (adım %d)" % SaveManager.tutorial_step())
	# Son Ev öğesi Uzay laboratuvarında bulunursa Ev tamamlanır (önceden yalnız bulunulan laboratuvara bakılıyordu)
	for id in GameData.discoverable_in_pack("home"):
		if id != "bread":
			SaveManager.discover(id)
	lab.lab_pack = "space"
	SaveManager.discover("bread")
	rec = lab.record_discovery("bread")
	check(rec.completed and SaveManager.data.badges.has("complete_home") and SaveManager.owns_hat("hat_crown"),
		"son Ev öğesi Uzay'da bulununca Ev tamamlandı, taç verildi")
	check(not SaveManager.data.badges.has("complete_space"), "Uzay tamamlanmış sayılmadı")
	rec = lab.record_discovery("bread")
	check(not rec.completed, "tamamlama bir kez kutlanır")
	lab.free()
	SaveManager.data = saved

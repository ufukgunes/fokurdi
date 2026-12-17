class_name LabScreen
extends Control
## Ana ekran: ortada Fokurdi, altta Malzeme Rafı, sağda müşteri kapısı, üstte Harita/Kitap.

const LIQUID_BY_CATEGORY := {
	"element": Color("7fd1ae"), "nature": Color("6cc4b8"), "weather": Color("7db9f0"),
	"plants": Color("8bd450"), "animals": Color("ff9ec4"), "things": Color("b79cf0"),
	"food": Color("ffb35c"), "space": Color("7c83f0"),
}
const IDLE_HUNGRY_SEC := 25.0
## Art arda bu kadar hapşırıkta (beklemeden, aktif deneyen ama takılan çocuk) dürtme gelir; iki katında iki malzeme.
const FAIL_NUDGE := 6

var main: Main
var params: Dictionary = {}
var lab_pack := "home"

var fokurdi: Fokurdi
var shelf: Shelf
var bubble: SpeechBubble
var customer: CustomerView
var drop_zone: DropZone
var pending := ""
var busy := false
var _delivering := false

var _pending_icon: ItemIcon
var _hand: Label
var _hand_tween: Tween
var _stars_lbl: Button
var _hints_lbl: Button
var _book_btn: Button
var _book_count: Label
var _idle := 0.0
var _rng := RandomNumberGenerator.new()
var _order_timer: SceneTreeTimer
var _hungry_count := 0
var _fail_streak := 0
var _nudged: Array = []


func _ready() -> void:
	lab_pack = params.get("pack", "home")
	SaveManager.mark_first_open()
	_rng.randomize()
	_build()
	_refresh_shelf()
	_refresh_counters()
	SaveManager.stars_changed.connect(func(_n): _refresh_counters())
	SaveManager.hints_changed.connect(func(_n): _refresh_counters())
	resized.connect(_layout)
	await get_tree().process_frame
	_layout()
	_start()


func _build() -> void:
	shelf = Shelf.new()
	add_child(shelf)
	shelf.item_tapped.connect(_on_shelf_tap)
	shelf.filter_changed.connect(func(_c): _refresh_tabs())
	var tabs := GridContainer.new()
	tabs.name = "ShelfTabs"
	tabs.columns = 2
	tabs.add_theme_constant_override("h_separation", 8)
	tabs.add_theme_constant_override("v_separation", 8)
	add_child(tabs)

	customer = CustomerView.new()
	add_child(customer)
	customer.item_delivered.connect(func(id): _try_deliver(id, get_global_mouse_position()))

	fokurdi = Fokurdi.new()
	add_child(fokurdi)
	fokurdi.hat_id = SaveManager.equipped_hat()

	drop_zone = DropZone.new()
	drop_zone.accepts = func(d): return d.get("type", "") == "item" and not busy
	drop_zone.dropped.connect(func(d, _p): _add_to_pot(d.id))
	drop_zone.hover_changed.connect(func(over): fokurdi.mouth_open = 1.0 if over else 0.0)
	add_child(drop_zone)

	_pending_icon = ItemIcon.make("water", 96)
	_pending_icon.visible = false
	_pending_icon.gui_input.connect(_on_pending_input)
	# Bırakma alanının çocuğu: ikonun üstüne bırakılan malzeme de kazana gider.
	drop_zone.add_child(_pending_icon)
	# ItemIcon._ready IGNORE yapar; sonra ayarla. PASS: dokunuşu alır, bırakmayı bırakma alanına iletir.
	_pending_icon.mouse_filter = Control.MOUSE_FILTER_PASS

	bubble = SpeechBubble.new()
	bubble.speaker = fokurdi
	add_child(bubble)

	# Üst çubuk
	var left := HBoxContainer.new()
	left.name = "TopLeft"
	left.add_theme_constant_override("separation", 14)
	add_child(left)
	var map_btn := UI.icon_button("🗺️")
	map_btn.pressed.connect(func(): main.goto("map"))
	left.add_child(map_btn)
	var wardrobe_btn := UI.icon_button("👒")
	wardrobe_btn.pressed.connect(func(): main.goto("wardrobe"))
	left.add_child(wardrobe_btn)
	if SaveManager.profiles().size() > 1:
		var avatar_btn := UI.icon_button(SaveManager.avatar())
		avatar_btn.name = "AvatarButton"
		avatar_btn.pressed.connect(_pick_profile)
		left.add_child(avatar_btn)

	var right := HBoxContainer.new()
	right.name = "TopRight"
	right.add_theme_constant_override("separation", 14)
	add_child(right)
	_stars_lbl = UI.text_button("🌟 0", 34)
	_stars_lbl.pressed.connect(func(): main.goto("wardrobe"))
	right.add_child(_stars_lbl)
	_hints_lbl = UI.text_button("💡 0", 34)
	_hints_lbl.pressed.connect(func(): main.goto("book", {"pack": lab_pack}))
	right.add_child(_hints_lbl)
	var book_box := VBoxContainer.new()
	book_box.add_theme_constant_override("separation", 0)
	_book_btn = UI.icon_button("📖")
	_book_btn.pressed.connect(func(): main.goto("book", {"pack": lab_pack}))
	book_box.add_child(_book_btn)
	_book_count = UI.label("", 20, Color("f2e9c9") if Background.is_dark(lab_pack) else UI.COPPER_DARK)
	_book_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	book_box.add_child(_book_count)
	right.add_child(book_box)
	var parent_btn := UI.icon_button("🔒", 72, 30)
	parent_btn.modulate.a = 0.75
	parent_btn.pressed.connect(func(): main.open_parent_gate(func(): main.goto("parent")))
	right.add_child(parent_btn)

	_hand = UI.emoji_label("👆", 84)
	_hand.size = Vector2(110, 110)
	_hand.visible = false
	add_child(_hand)


func _layout() -> void:
	var w := size.x
	var h := size.y
	shelf.position = Vector2(20, h - 172)
	shelf.size = Vector2(w - 40, 156)
	var cust_w := 300.0
	customer.position = Vector2(w - cust_w - 16, 140)
	customer.size = Vector2(cust_w, h - 140 - 180)
	var cx := (w - cust_w) * 0.55
	fokurdi.position = Vector2(cx - fokurdi.size.x / 2.0, h - 172 - fokurdi.size.y - 4)
	fokurdi.reset_base()
	drop_zone.position = Vector2(cx - 300, fokurdi.position.y - 90)
	drop_zone.size = Vector2(600, fokurdi.size.y + 100)
	var tl: Control = get_node("TopLeft")
	tl.position = Vector2(18, 14)
	var tr: Control = get_node("TopRight")
	tr.reset_size()
	tr.position = Vector2(w - tr.size.x - 18, 14)
	var tabs: Control = get_node("ShelfTabs")
	tabs.reset_size()
	tabs.position = Vector2(18, h - 180 - tabs.size.y)
	# Balon kazanın soluna yaslanır (yüzü kapatmasın); kategori düğmeleri görünürken onları da örtmesin diye daralır.
	bubble.right_edge = fokurdi.face_left_x()
	bubble.avoid = Rect2(tabs.position, tabs.size) if tabs.visible else Rect2()
	bubble.position = Vector2(maxf(8.0, bubble.right_edge - bubble.size.x), fokurdi.position.y - 40)
	_place_pending()


func _place_pending() -> void:
	var m := fokurdi.mouth_global() - drop_zone.get_global_transform().origin
	_pending_icon.position = m - _pending_icon.size / 2.0 + Vector2(0, -36)


func _refresh_counters() -> void:
	_stars_lbl.text = "🌟 %d" % SaveManager.stars()
	_hints_lbl.text = "💡 %d" % SaveManager.hints()
	var total := GameData.discoverable_in_pack(lab_pack).size()
	var unseen := SaveManager.unseen_count(lab_pack)
	_book_count.text = ("🌟 " if unseen > 0 else "") + "%d / %d" % [SaveManager.discovered_count(lab_pack), total]


## Bu laboratuvarın rafında kullanılabilen paketler. Ev laboratuvarında ilk sipariş teslim edilene kadar
## yalnız ücretsiz paketler: paketleri olan (ya da deneme sürümündeki) yeni çocuk öğreticiye
## 🌌/🦴 olmadan, dört elementle başlar (karar #65). Paket laboratuvarları hep bütün paketleri görür.
func shelf_packs() -> Array:
	var owned := Store.owned_pack_ids()
	if lab_pack == "home" and SaveManager.tutorial_step() < 3:
		return owned.filter(func(p): return GameData.is_free_pack(p))
	return owned


func available_items() -> Array[String]:
	var owned := shelf_packs()
	var out: Array[String] = GameData.base_items(owned)
	for id in SaveManager.data.discovered:
		if GameData.has_item(id) and RecipeResolver.is_available(GameData.item(id), owned):
			out.append(id)
	if lab_pack != "home":
		return pack_shelf_order(out, lab_pack)
	return out


## Paket laboratuvarının raf sırası (tools/Balance.tscn de bunu kullanır). Hiçbir şey gizlenmez, yalnız sıralanır:
## 1) paketin öğeleri; 2) paketin başlangıç öğesiyle (Dinozor'da Fosil) doğrudan tarif veren Ev öğeleri;
## 3) paketin diğer tariflerinde malzeme olanlar (Uzay'da Toprak, Taş, Metal...); 4) kalanlar.
## Sıra sabittir (keşif durumuna göre değişmez): çocuğun kullandığı öğe yer değiştirmesin.
static func pack_shelf_order(items: Array, pack: String) -> Array[String]:
	var useful := pack_ingredients(pack)
	var starters := pack_starters(pack)
	var first: Array[String] = []
	var start: Array[String] = []
	var helpers: Array[String] = []
	var rest: Array[String] = []
	for id in items:
		if GameData.pack_of(id) == pack:
			first.append(id)
		elif starters.has(id):
			start.append(id)
		elif useful.has(id):
			helpers.append(id)
		else:
			rest.append(id)
	first.append_array(start)
	first.append_array(helpers)
	first.append_array(rest)
	return first


## Paketin başlangıç öğeleriyle (is_base) bu pakette bir sonuç veren diğer malzemeler.
static func pack_starters(pack: String) -> Dictionary:
	var bases := {}
	for id in GameData.item_ids:
		if GameData.items[id].is_base and GameData.items[id].pack == pack:
			bases[id] = true
	var out := {}
	for r in GameData.recipes.values():
		if GameData.pack_of(r.result) != pack:
			continue
		if bases.has(r.a) and not bases.has(r.b):
			out[r.b] = true
		elif bases.has(r.b) and not bases.has(r.a):
			out[r.a] = true
	return out


## Sonucu bu pakette olan tariflerin malzemeleri.
static func pack_ingredients(pack: String) -> Dictionary:
	var out := {}
	for r in GameData.recipes.values():
		if GameData.pack_of(r.result) == pack:
			out[r.a] = true
			out[r.b] = true
	return out


## İlk sipariş teslim edildi: Ev rafında bekletilen paket temelleri (karar #65) rafa eklenir.
func _reveal_pack_bases() -> void:
	var items := available_items()
	for i in items.size():
		if not shelf.has_item(items[i]):
			shelf.add_item(items[i], false, i)
	_refresh_tabs()


func _refresh_shelf() -> void:
	shelf.set_items(available_items())
	_refresh_tabs()


const TABS_MIN_ITEMS := 16


## Rafın kategori düğmeleri (yazısız ikonlar). Raf kısayken gizli.
func _refresh_tabs() -> void:
	var tabs: GridContainer = get_node("ShelfTabs")
	for c in tabs.get_children():
		# Hemen ızgaradan çıkar: yoksa ertelenmiş _layout eski + yeni düğmeleri birlikte ölçer,
		# ızgara iki kat uzun sanılıp üst düğmelerin üstüne kayar.
		tabs.remove_child(c)
		c.queue_free()
	var cats := shelf.categories()
	tabs.visible = available_items().size() >= TABS_MIN_ITEMS and cats.size() > 1
	if not tabs.visible:
		return
	var keys: Array[String] = [""]
	keys.append_array(cats)
	for c in keys:
		var b := UI.icon_button("⭐" if c == "" else BookScreen.CATEGORY_ICONS.get(c, "•"), 64, 30)
		b.custom_minimum_size = Vector2(70, 64)
		var col := Color("fffaf2") if c == "" else UI.category_color(c)
		var sel := shelf.filter == c
		b.add_theme_stylebox_override("normal", UI.box(col, 18, 5 if sel else 2, UI.COPPER if sel else col.darkened(0.15)))
		b.pressed.connect(shelf.set_filter.bind(c))
		tabs.add_child(b)
	if is_inside_tree():
		_layout.call_deferred()


func on_purchase(_pid: String) -> void:
	_refresh_shelf()


# --------------------------------------------------------------- akış

func _start() -> void:
	fokurdi.play(Fokurdi.State.IDLE)
	var step := SaveManager.tutorial_step()
	if step == 0:
		await get_tree().create_timer(0.6).timeout
		fokurdi.play(Fokurdi.State.HUNGRY)
		bubble.say(Loc.t("ui.hungry"), 3.0)
		Audio.say("ui.hungry")
		_tutorial_point("water")
		return
	var daily := check_daily()
	var intro := pack_intro_pair()
	if step >= 2:
		_resume_or_next_order(5.5 if not intro.is_empty() else 1.2)
	if not intro.is_empty():
		if daily:
			await get_tree().create_timer(3.2).timeout
			if not is_inside_tree():
				return
		_show_pack_intro(intro)


## Her çocuğun günün ilk girişinde bir ipucu hakkı hediye. Laboratuvara girerken, uygulama
## arka plandan dönünce ve Fokurdi yeni günde uyanınca denenir (gece açık kalan uygulama).
func check_daily() -> bool:
	if SaveManager.tutorial_step() == 0 or Settings.is_time_up():
		return false
	if not SaveManager.check_daily_login(Settings.today()):
		return false
	SaveManager.add_hints(1)
	bubble.say(Loc.t("ui.daily_hint"), 3.0, [])
	Audio.say("ui.daily_hint")
	Audio.play("star")
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if is_inside_tree() and not busy and main != null and not main.has_overlay():
			check_daily()


## Paket laboratuvarına ilk giriş (çocuk başına bir kez): paketin temel öğesi (🌌, 🦴) ve onunla
## yeni bir şey yapan, rafta olan bir malzeme. Ölçümde çocuklar en çok burada takılıyor (DECISIONS #40).
func pack_intro_pair() -> Array:
	if lab_pack == "home" or SaveManager.data.badges.has("lab_intro_" + lab_pack):
		return []
	var have := {}
	for id in available_items():
		have[id] = true
	var owned := Store.owned_pack_ids()
	for base in GameData.base_items([lab_pack]):
		if GameData.pack_of(base) != lab_pack:
			continue
		for r in GameData.recipes.values():
			var other := ""
			if r.a == base:
				other = r.b
			elif r.b == base:
				other = r.a
			else:
				continue
			if have.has(other) and not have.has(r.result) and RecipeResolver.is_available(GameData.item(r.result), owned):
				return [base, other]
	return []


func _show_pack_intro(pair: Array) -> void:
	SaveManager.data.badges.append("lab_intro_" + lab_pack)
	SaveManager.mark_dirty()
	fokurdi.play(Fokurdi.State.HAPPY)
	bubble.say(Loc.t("ui.lab_intro"), 4.5, [pair[0], "+", pair[1]])
	Audio.say("ui.lab_intro")
	_clear_nudge()
	_nudged = pair.duplicate()
	shelf.set_filter("")
	for id in _nudged:
		shelf.highlight(id, true)
	shelf.scroll_to_item(pair[0])


func _process(delta: float) -> void:
	if busy or main == null or main.has_overlay() or fokurdi.state == Fokurdi.State.SLEEPY:
		_idle = 0.0
		return
	_idle += delta
	if _idle > IDLE_HUNGRY_SEC:
		_idle = 0.0
		_hungry_count += 1
		fokurdi.play(Fokurdi.State.HUNGRY)
		if _hungry_count >= 2 and SaveManager.tutorial_step() >= 1:
			_nudge()
		else:
			bubble.say(Loc.t("ui.what_now"), 2.5)
			Audio.say("ui.what_now")


## Takılan çocuğa yardım: yapılabilecek yeni bir tarifin malzemelerini rafta parlatır.
## İlk yardımda yalnızca bir malzeme, sonrakilerde ikisi birden gösterilir.
func _nudge() -> void:
	var owned := shelf_packs()
	var known: Array = GameData.base_items(owned)
	known.append_array(SaveManager.data.discovered)
	var r := HintManager.suggest_pair(known, GameData.recipes, GameData.items, owned, customer.wants(), lab_pack)
	if r.is_empty():
		bubble.say(Loc.t("ui.what_now"), 2.5)
		return
	var both := _hungry_count >= 3
	var icons: Array = [r.a, "+", r.b if both else "shadow:" + String(r.b)]
	bubble.say(Loc.t("ui.nudge"), 4.0, icons)
	Audio.say("ui.nudge")
	_clear_nudge()
	_nudged = [r.a, r.b] if both else [r.a]
	shelf.set_filter("")
	for id in _nudged:
		shelf.highlight(id, true)
		shelf.scroll_to_item(id)


func _on_failed_try() -> void:
	_fail_streak += 1
	if SaveManager.tutorial_step() < 1:
		return
	if _fail_streak == FAIL_NUDGE:
		_hungry_count = maxi(_hungry_count, 2)
		_nudge()
	elif _fail_streak == FAIL_NUDGE * 2:
		_hungry_count = maxi(_hungry_count, 3)
		_nudge()


func _clear_nudge() -> void:
	for id in _nudged:
		shelf.highlight(id, false)
	_nudged = []


func _on_shelf_tap(id: String, from: Vector2) -> void:
	if busy:
		return
	_idle = 0.0
	Audio.say(id)
	# Kısa dokunuş: öğe kazana uçar.
	await _fly(id, from, fokurdi.mouth_global(), 0.35)
	_add_to_pot(id)


func _fly(id: String, from_g: Vector2, to_g: Vector2, dur: float) -> void:
	var ic := ItemIcon.make(id, 96)
	add_child(ic)
	var origin := get_global_transform().origin
	ic.position = from_g - origin - ic.size / 2.0
	ic.pivot_offset = ic.size / 2.0
	var mid := (from_g + to_g) / 2.0 + Vector2(0, -160)
	var tw := ic.create_tween()
	tw.tween_method(_fly_step.bind(ic, from_g - origin, mid - origin, to_g - origin), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE)
	await tw.finished
	ic.queue_free()


func _fly_step(t: float, ic: Control, a: Vector2, m: Vector2, b: Vector2) -> void:
	var p := a.lerp(m, t).lerp(m.lerp(b, t), t)
	ic.position = p - ic.size / 2.0
	ic.scale = Vector2.ONE * lerpf(1.0, 0.7, t)


func _on_pending_input(event: InputEvent) -> void:
	# Yüzen malzemeye dokununca rafa geri döner.
	if event is InputEventMouseButton and event.pressed and not busy and pending != "":
		Audio.play("pop")
		pending = ""
		_pending_icon.visible = false


func _add_to_pot(id: String) -> void:
	if busy:
		return
	_idle = 0.0
	Audio.play("blup")
	fokurdi.mouth_open = 0.0
	if pending == "":
		pending = id
		_show_pending(id)
		if SaveManager.tutorial_step() == 0:
			_tutorial_point("fire" if id == "water" else "water")
		return
	busy = true
	SaveManager.count_stat("mixes")
	var a := pending
	pending = ""
	_hide_pending()
	_hide_hand()
	fokurdi.play(Fokurdi.State.MIXING)
	await fokurdi.state_finished
	if _leaving():
		# Çocuk karışım bitmeden başka ekrana geçti ve animasyon o karede bitti: sonuç işlenmez. İşlenseydi keşif
		# kartsız yazılır, aynı karede kurulan yeni laboratuvarın rafında da görünmezdi (maymun testi, tohum 107).
		return
	var res := RecipeResolver.resolve(a, id, GameData.recipes, GameData.items, Store.owned_pack_ids())
	match res.status:
		RecipeResolver.Status.NONE:
			SaveManager.count_stat("sneezes")
			fokurdi.play(Fokurdi.State.SNEEZE)
			bubble.say(Loc.t("ui.sneeze"), 1.4)
			Audio.say("ui.sneeze")
			Settings.vibrate(25)
			await get_tree().create_timer(0.35).timeout
			# Malzemeler hapşırıkla rafa geri uçar (ceza değil, komik an).
			var mouth := fokurdi.mouth_global()
			_fly(a, mouth, shelf.slot_global_center(a), 0.5)
			await _fly(id, mouth, shelf.slot_global_center(id), 0.55)
			if fokurdi.state == Fokurdi.State.SNEEZE:
				await fokurdi.state_finished
			if SaveManager.tutorial_step() == 0:
				_tutorial_point("water")
			else:
				_on_failed_try()
		RecipeResolver.Status.LOCKED:
			fokurdi.play(Fokurdi.State.HUNGRY)
			var pack_name := Loc.t("pack." + String(res.pack))
			bubble.say(Loc.f("ui.locked_recipe", {"pack": pack_name}), 2.5, ["shadow:" + String(res.result)])
			Audio.say("ui.locked_elsewhere")
			# Tam ekran "büyüğünü çağır" kartı paket başına oturumda bir kez (spec 6.3: ısrarcı satış pop-up'ı yok);
			# sonrakilerde yalnız balon + gölge.
			if main.first_locked_hint(res.pack):
				await get_tree().create_timer(1.6).timeout
				await main.show_call_adult(res.pack)
			else:
				await get_tree().create_timer(1.2).timeout
		RecipeResolver.Status.OK:
			await _on_result(res.result)
	busy = false


func _on_result(rid: String) -> void:
	var is_new := SaveManager.discover(rid)
	# Kayıt işleri (öğretici adımı, rozet, taç) hemen yapılır: keşif kartından önce çocuk başka ekrana
	# geçerse ya da profil değiştirirse de kaybolmasınlar. Görsel/sesli kutlama sonra gelir.
	var rec := record_discovery(rid) if is_new else {}
	var cat: String = GameData.item(rid).get("category", "element")
	fokurdi.set_liquid(LIQUID_BY_CATEGORY.get(cat, Fokurdi.DEFAULT_LIQUID))
	if is_new:
		_hungry_count = 0
		_fail_streak = 0
		_clear_nudge()
		Settings.vibrate(80 if GameData.is_big(rid) else 40)
		fokurdi.play(Fokurdi.State.DISCOVER)
		Audio.play("big_discover" if GameData.is_big(rid) else "discover")
		bubble.say(Loc.t("ui.discover"), 1.2)
		await get_tree().create_timer(0.55).timeout
		await main.show_discovery(rid)
		shelf.add_item(rid, true, available_items().find(rid))
		_refresh_tabs()
		customer.refresh_known()
		_refresh_counters()
		await _after_discovery(rid, rec)
	else:
		fokurdi.play(Fokurdi.State.KNOWN)
		Audio.play("known")
		Audio.say_seq([rid, "ui.known"])
		bubble.say(Loc.t("ui.known"), 1.8, [rid])
		await fokurdi.state_finished
	if customer.has_order() and customer.wants() == rid:
		await get_tree().create_timer(0.3).timeout
		await _try_deliver(rid, fokurdi.mouth_global())


## Yeni keşfin kalıcı sonuçları: öğretici adımı ve paket bitirme rozeti + taç.
## {step_before, completed} döner; kutlamayı _after_discovery yapar.
func record_discovery(rid: String) -> Dictionary:
	var step := SaveManager.tutorial_step()
	# Öğretici su + ateşi gösterir; eli izlemeden başka bir şey keşfeden çocuk da karıştırmayı öğrenmiştir.
	# (Yalnız buharda ilerlerse öğretici adım 0'da kalıyor, siparişler hiç başlamıyordu.)
	if step == 0:
		SaveManager.set_tutorial_step(1)
	elif step == 1 and SaveManager.discovered_count() >= 2:
		SaveManager.set_tutorial_step(2)
	# Keşfin kendi paketi tamamlandı mı? (Uzay laboratuvarında son Ev öğesi bulunursa Ev tamamlanır.)
	var pack := GameData.pack_of(rid)
	var badge := "complete_" + pack
	var completed := false
	if pack != "" and not SaveManager.data.badges.has(badge) and SaveManager.discovered_count(pack) >= GameData.discoverable_in_pack(pack).size():
		SaveManager.data.badges.append(badge)
		SaveManager.give_hat("hat_crown")
		SaveManager.mark_dirty()
		completed = true
	return {"step_before": step, "completed": completed}


func _after_discovery(rid: String, rec: Dictionary) -> void:
	var step: int = rec.get("step_before", SaveManager.tutorial_step())
	if step == 0:
		_hide_hand()
		fokurdi.play(Fokurdi.State.HAPPY)
		bubble.say(Loc.t("ui.try_yourself"), 3.0)
		Audio.say("ui.try_yourself")
	elif step == 1 and SaveManager.tutorial_step() >= 2:
		_resume_or_next_order(1.5)
	elif step >= 2 and not customer.has_order():
		_resume_or_next_order(2.0)
	if rec.get("completed", false):
		fokurdi.play(Fokurdi.State.HAPPY)
		bubble.say(Loc.t("ui.lab_complete"), 4.0)
		Audio.say("ui.lab_complete")
		await get_tree().create_timer(3.5).timeout
		# Spec 6.3: bitiş anında heyecanla yeni yer önerisi -> ebeveyne gösterilecek kart.
		var next_pack := _next_paid_pack()
		if next_pack != "":
			bubble.say(Loc.t("ui.new_place"), 2.5)
			Audio.say("ui.new_place")
			await get_tree().create_timer(2.0).timeout
			await main.show_call_adult(next_pack)
	# %60'ta yeni yerlerin önizlemesi açılır.
	var ratio := float(SaveManager.discovered_count("home")) / maxf(1.0, GameData.discoverable_in_pack("home").size())
	if lab_pack == "home" and ratio >= 0.6 and not SaveManager.data.badges.has("map_preview"):
		SaveManager.data.badges.append("map_preview")
		SaveManager.mark_dirty()
		bubble.say(Loc.t("ui.new_place"), 3.5)
		Audio.say("ui.new_place")


func _show_pending(id: String) -> void:
	_pending_icon.set_item(id)
	_place_pending()
	_pending_icon.visible = true
	UI.pop_in(_pending_icon, 0.3)
	var tw := _pending_icon.create_tween().set_loops(3)
	tw.tween_property(_pending_icon, "position:y", _pending_icon.position.y - 8, 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_pending_icon, "position:y", _pending_icon.position.y, 0.5).set_trans(Tween.TRANS_SINE)


func _hide_pending() -> void:
	var tw := _pending_icon.create_tween()
	tw.tween_property(_pending_icon, "scale", Vector2(0.2, 0.2), 0.15)
	tw.tween_callback(_pending_icon.hide)


## Ekran kapanıyor mu? Main.goto eski ekranı kare sonunda siler; o karede biten bir bekleme kayda yazmamalı,
## yoksa aynı karede kurulan yeni ekran eski durumu gösterir (kartsız keşif, ikinci kez ödüllenen sipariş).
func _leaving() -> bool:
	return not is_inside_tree() or is_queued_for_deletion()


# --------------------------------------------------------------- siparişler

func _resume_or_next_order(delay: float) -> void:
	var active: String = SaveManager.data.active_order
	if active != "":
		for o in GameData.orders:
			if o.id == active and not SaveManager.data.orders_done.has(o.id):
				_schedule_order(o, delay)
				return
	_schedule_order(_pick_order(), delay)


func _pick_order(exclude: String = "") -> Dictionary:
	var owned := shelf_packs()
	return OrderManager.pick(GameData.orders, SaveManager.data.orders_done, SaveManager.data.discovered,
		GameData.base_items(owned), GameData.recipes, GameData.items, owned, _rng, exclude, lab_pack)


func _schedule_order(o: Dictionary, delay: float) -> void:
	if o.is_empty():
		return
	var t := get_tree().create_timer(delay)
	_order_timer = t
	await t.timeout
	if _order_timer != t or _leaving() or customer.has_order():
		return
	SaveManager.data.active_order = o.id
	SaveManager.mark_dirty()
	customer.arrive(o)
	await get_tree().create_timer(0.8).timeout
	var cust_name := Loc.t("customer." + String(o.customer))
	bubble.say(cust_name + ": " + customer.line(), 3.5, [], false)


func _try_deliver(id: String, from_g: Vector2) -> void:
	if not customer.has_order() or _delivering:
		return
	if id != customer.wants():
		customer.shake()
		bubble.say(Loc.t("ui.not_this"), 1.6)
		Audio.say("ui.not_this")
		return
	# Uçuş sürerken sipariş hâlâ açık görünür; ikinci bırakış ikinci kez ödüllendirmesin.
	_delivering = true
	var o := customer.order.duplicate()
	await _fly(id, from_g, customer.target_global(), 0.45)
	_delivering = false
	if _leaving():
		return  # sipariş açık kalır; çocuk dönünce müşteri aynı siparişle gelir
	if not o.get("repeat", false) and not SaveManager.data.orders_done.has(o.id):
		SaveManager.data.orders_done.append(o.id)
	SaveManager.data.active_order = ""
	SaveManager.add_stars(int(o.stars))
	SaveManager.add_hints(1)
	Audio.play("star")
	customer.leave_happy()
	fokurdi.play(Fokurdi.State.HAPPY)
	bubble.say(Loc.t("ui.thanks") + "  " + "🌟".repeat(int(o.stars)) + "  +💡", 2.5)
	Audio.say("ui.thanks")
	if SaveManager.tutorial_step() < 3:
		SaveManager.set_tutorial_step(3)
		_reveal_pack_bases()
	_schedule_order(_pick_order(o.id), 4.0)


# --------------------------------------------------------------- öğretici el

func _tutorial_point(id: String) -> void:
	_hide_hand()
	shelf.highlight("water", id == "water")
	shelf.highlight("fire", id == "fire")
	var from := shelf.slot_global_center(id) - get_global_transform().origin
	var to := fokurdi.mouth_global() - get_global_transform().origin
	_hand.visible = true
	_hand.position = from - Vector2(30, 10)
	_hand_tween = _hand.create_tween().set_loops()
	_hand_tween.tween_property(_hand, "position", from - Vector2(30, 10), 0.01)
	_hand_tween.tween_property(_hand, "modulate:a", 1.0, 0.2)
	_hand_tween.tween_property(_hand, "position", to - Vector2(30, 10), 1.1).set_trans(Tween.TRANS_SINE)
	_hand_tween.tween_property(_hand, "modulate:a", 0.0, 0.3)
	_hand_tween.tween_interval(0.4)


func _hide_hand() -> void:
	if _hand_tween and _hand_tween.is_valid():
		_hand_tween.kill()
	_hand.visible = false
	shelf.highlight("water", false)
	shelf.highlight("fire", false)


## Sahip olunmayan ilk ücretli paket (yoksa "").
func _next_paid_pack() -> String:
	for p in GameData.pack_ids:
		if GameData.packs[p].status == "paid" and not Store.is_pack_owned(p):
			return p
	return ""

func _pick_profile() -> void:
	var picker := ProfilePicker.new()
	picker.main = main
	main.add_overlay(picker)
	await picker.picked
	main.goto("lab")
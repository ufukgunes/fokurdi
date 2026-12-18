class_name ParentZoneScreen
extends Control
## Ebeveyn Alanı (kilit arkasında): ilerleme raporu, süre sınırı, dil, ses, satın alma, sıfırlama.

var main: Main
var params: Dictionary = {}
var _list: VBoxContainer
var _scroll: ScrollContainer
var _status: Label
var _packs_section: Control
var _reset_btn: Button
var _reset_hold := 0.0
var _reset_holding := false
var _licenses: TextEdit


func _ready() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 24; root.offset_right = -24; root.offset_top = 14; root.offset_bottom = -14
	root.add_theme_constant_override("separation", 10)
	add_child(root)
	var top := HBoxContainer.new()
	root.add_child(top)
	var back := UI.icon_button("✖️", 80, 34)
	back.pressed.connect(func(): main.goto("lab"))
	top.add_child(back)
	var title := UI.label(Loc.t("ui.parent_zone"), 40)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(title)
	_status = UI.label("", 24, Color("2e7d32"))
	top.add_child(_status)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 16)
	_scroll.add_child(_list)

	_build_report()
	_build_experiments()
	_build_profiles()
	_build_time()
	_build_language()
	_build_audio()
	_packs_section = _build_packs()
	_build_reset()
	_build_privacy()
	if show_test_metrics():
		_build_test_metrics()
	UI.pass_touch_scroll(_list)   # kartların üstünden de parmakla kaysın

	Store.purchase_failed.connect(_on_purchase_failed)
	Store.purchase_completed.connect(_on_purchase_completed)
	Store.restore_finished.connect(func(): _flash(Loc.t("ui.restore_done")))
	Store.purchase_pending.connect(func(_id): _flash(Loc.t("ui.purchase_pending"), UI.COPPER_DARK))
	if params.has("flash"):
		_flash(String(params.flash))
	if params.has("focus_pack"):
		await get_tree().process_frame
		await get_tree().process_frame
		_scroll.ensure_control_visible(_packs_section)


func _section(title: String) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.box(Color.WHITE, 22, 2, Color("e7d8c8")))
	_list.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(UI.label(title, 30, UI.COPPER_DARK))
	return v


func _text(parent: Control, s: String, sz: int = 24) -> Label:
	var l := UI.label(s, sz)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


var _flash_tween: Tween


## Ara bellek ekrana bağlı: ekran kapanırsa onunla durur (askıda bekleyen işlev kalmaz).
func _flash(msg: String, col: Color = Color("2e7d32")) -> void:
	_status.text = msg
	_status.add_theme_color_override("font_color", col)
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_callback(func(): _status.text = "").set_delay(FLASH_SEC)


const FLASH_SEC := 4.0


# --------------------------------------------------------------- rapor

func _build_report() -> void:
	var title := "📊 " + Loc.t("ui.report")
	if SaveManager.profiles().size() > 1:
		title += "  —  " + SaveManager.avatar()
	var v := _section(title)
	var r := progress_report()
	_text(v, Loc.f("ui.report_week", {"n": r.week}))
	for p in GameData.lab_packs():
		_text(v, "%s — %s" % [Loc.t("pack." + p), Loc.f("ui.report_total", {"n": SaveManager.discovered_count(p), "total": GameData.discoverable_in_pack(p).size()})])
	_text(v, Loc.f("ui.report_colors", {"n": SaveManager.data.color_done.size(), "total": GameData.color_orders.size()}))
	var concepts: Array = r.concepts
	_text(v, Loc.f("ui.report_concepts", {"list": ", ".join(concepts) if not concepts.is_empty() else Loc.t("ui.none_yet")}))
	var fav: String = r.favorite
	_text(v, Loc.f("ui.report_fav", {"item": (GameData.icon(fav) + " " + Loc.item_name(fav)) if fav != "" else Loc.t("ui.none_yet")}))
	_text(v, Loc.f("ui.report_today", {"min": int(Settings.played_today_sec() / 60.0)}))
	var ws := WeekChart.week_series(SaveManager.data.discovery_log, SaveManager.data.playtime, Loc.lang)
	var charts := HBoxContainer.new()
	charts.add_theme_constant_override("separation", 40)
	v.add_child(charts)
	var c1 := WeekChart.new()
	c1.set_data(Loc.t("ui.chart_discoveries"), ws.discoveries, ws.days)
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	charts.add_child(c1)
	var c2 := WeekChart.new()
	c2.set_data(Loc.t("ui.chart_minutes"), ws.minutes, ws.days)
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	charts.add_child(c2)


## {week, concepts, favorite} — testlerde de kullanılır.
static func progress_report() -> Dictionary:
	var now := int(Time.get_unix_time_from_system())
	var week := 0
	var log: Dictionary = SaveManager.data.discovery_log
	for id in log:
		if now - int(log[id]) <= 7 * 24 * 3600:
			week += 1
	var concept_keys: Array = []
	for id in SaveManager.data.discovered:
		var c: String = GameData.item(id).get("concept", "")
		if c != "" and not concept_keys.has(c):
			concept_keys.append(c)
	if not SaveManager.data.color_done.is_empty():
		concept_keys.append("colors")
	var concepts: Array = []
	for c in concept_keys:
		concepts.append(Loc.t("concept." + String(c)))
	var fav := ""
	var best := 0
	var counts: Dictionary = SaveManager.data.made_counts
	for id in counts:
		if int(counts[id]) > best and GameData.has_item(id):
			best = int(counts[id])
			fav = id
	return {"week": week, "concepts": concepts, "favorite": fav}


# --------------------------------------------------------------- süre

func _build_time() -> void:
	var v := _section("⏰ " + Loc.t("ui.time_limit"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	for m in Settings.TIME_OPTIONS:
		var b := UI.text_button(Loc.t("ui.off") if m == 0 else Loc.f("ui.minutes", {"n": m}), 26)
		b.toggle_mode = true
		b.button_pressed = Settings.time_limit_min() == m
		b.add_theme_stylebox_override("pressed", UI.box(Color("ffd7a8"), 22, 4, UI.COPPER))
		b.pressed.connect(_on_time.bind(m, row))
		row.add_child(b)
	var ext := UI.text_button(Loc.t("ui.extend"), 24)
	ext.pressed.connect(_extend)
	v.add_child(ext)


func _on_time(m: int, row: HBoxContainer) -> void:
	Settings.set_time_limit(m)
	for i in row.get_child_count():
		var b: Button = row.get_child(i)
		b.button_pressed = Settings.TIME_OPTIONS[i] == m


# --------------------------------------------------------------- dil

func _build_language() -> void:
	var v := _section("🌐 " + Loc.t("ui.language"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	for l in ["tr", "en"]:
		var b := UI.text_button(Loc.t("ui.lang_" + l), 26)
		b.toggle_mode = true
		b.button_pressed = Loc.lang == l
		b.add_theme_stylebox_override("pressed", UI.box(Color("ffd7a8"), 22, 4, UI.COPPER))
		b.pressed.connect(_set_lang.bind(l))
		row.add_child(b)
	var bi := CheckBox.new()
	bi.text = Loc.t("ui.bilingual")
	bi.add_theme_font_size_override("font_size", 24)
	bi.button_pressed = Settings.bilingual()
	bi.toggled.connect(func(on): Settings.set_bilingual(on))
	v.add_child(bi)


# --------------------------------------------------------------- ses

func _build_audio() -> void:
	var v := _section("🔊 " + Loc.t("ui.sfx") + " / " + Loc.t("ui.music"))
	for pair in [["ui.music", Settings.music_vol(), "music"], ["ui.sfx", Settings.sfx_vol(), "sfx"]]:
		var row := HBoxContainer.new()
		v.add_child(row)
		var l := UI.label(Loc.t(pair[0]), 24)
		l.custom_minimum_size.x = 200
		row.add_child(l)
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.05
		s.value = pair[1]
		s.custom_minimum_size = Vector2(420, 48)
		if pair[2] == "music":
			s.value_changed.connect(func(x): Settings.set_music_vol(x))
		else:
			s.value_changed.connect(_set_sfx)
		row.add_child(s)
	var vib := CheckBox.new()
	vib.text = Loc.t("ui.vibration")
	vib.add_theme_font_size_override("font_size", 24)
	vib.button_pressed = Settings.vibration()
	vib.toggled.connect(func(on): Settings.set_vibration(on))
	v.add_child(vib)
	var dv := CheckBox.new()
	dv.text = Loc.t("ui.device_voice")
	dv.add_theme_font_size_override("font_size", 24)
	dv.button_pressed = Settings.device_voice()
	dv.toggled.connect(func(on): Settings.set_device_voice(on))
	v.add_child(dv)


# --------------------------------------------------------------- kapalı test ölçümleri

## Web deneme sürümünde ve hata ayıklama derlemesinde (cihaz denemesi); mağaza sürümünde görünmez.
static func show_test_metrics() -> bool:
	return Store.playtest or OS.is_debug_build()


static func test_metric_lines(m: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not m.known:
		out.append(Loc.t("test.unknown_start"))
	else:
		var s: String = "—" if m.first_discovery_sec < 0 else str(m.first_discovery_sec)
		out.append(Loc.f("test.first_discovery", {"s": s}))
		out.append(Loc.f("test.first_minutes", {"n": m.first_minutes_count, "min": SaveManager.FIRST_MINUTES}))
	out.append(Loc.f("test.mixes", {"n": m.mixes, "k": m.sneezes}))
	out.append(Loc.f("test.hints", {"n": m.hints_used, "d": m.discoveries, "min": m.minutes}))
	return out


func _build_test_metrics() -> void:
	var title := "🔬 " + Loc.t("test.title")
	if SaveManager.profiles().size() > 1:
		title += "  —  " + SaveManager.avatar()
	var v := _section(title)
	_text(v, Loc.t("test.note"), 18)
	for line in test_metric_lines(SaveManager.test_metrics(SaveManager.data)):
		_text(v, line)


# --------------------------------------------------------------- satın alma

func _build_packs() -> Control:
	var v := _section("🧪 " + Loc.t("ui.packs"))
	if Store.playtest:
		_text(v, "🧪 " + Loc.t("ui.store_playtest"), 20)
	elif Store.is_mock():
		_text(v, "🧪 " + Loc.t("ui.store_mock"), 20)
	elif not Store.is_available():
		_text(v, "⚠️ " + Loc.t("ui.store_unavailable"), 20)
	_pack_row(v, "all", Store.PACK_ALL)
	for p in GameData.pack_ids:
		var info: Dictionary = GameData.packs[p]
		if info.status == "free":
			continue
		_pack_row(v, p, info.product_id)
	if not Store.playtest:
		var restore := UI.text_button("🔄 " + Loc.t("ui.restore"), 24)
		restore.pressed.connect(func(): Store.restore())
		v.add_child(restore)
	return v.get_parent()


func _pack_row(v: VBoxContainer, p: String, product_id: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	var icon: String = "♾️" if p == "all" else GameData.packs[p].icon
	row.add_child(UI.emoji_label(icon, 52))
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	col.add_child(UI.label(Loc.t("pack." + p), 28))
	var learn := UI.label(pack_blurb(p), 20, UI.INK.lightened(0.25))
	learn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(learn)
	var soon: bool = p != "all" and GameData.packs[p].status == "soon"
	var owned: bool = (Store.playtest or Store.owned_products().has(Store.PACK_ALL)) if p == "all" else Store.is_pack_owned(p)
	if owned:
		row.add_child(UI.label(Loc.t("ui.owned"), 26, Color("2e7d32")))
	elif soon:
		row.add_child(UI.label("⏳ " + Loc.t("ui.coming_soon"), 24, UI.COPPER_DARK))
	else:
		var b := UI.text_button(("%s  %s" % [Loc.t("ui.buy"), Store.price(product_id)]).strip_edges(), 26)
		b.disabled = not Store.is_available()
		b.pressed.connect(_buy.bind(product_id, p))
		row.add_child(b)


var _buying := {}   # beklenen satın alma: ürün id -> paket


## Sinyal bu ekrana bağlı (await değil): ekran kapanınca bağlantı da gider, askıda işlev kalmaz.
func _buy(product_id: String, p: String) -> void:
	_buying[product_id] = p
	Store.purchase(product_id)


func _on_purchase_completed(product_id: String) -> void:
	if not _buying.has(product_id) or not is_inside_tree():
		return
	var p: String = _buying[product_id]
	_buying.clear()
	# Ekran yeniden kurulur (paket satırları "sahip" olur); teşekkür yeni ekranda görünür, paketler bölümü açık kalır
	main.goto("parent", {"flash": Loc.f("ui.purchase_ok", {"pack": Loc.t("pack." + p)}), "focus_pack": true})


## Ebeveyn bilerek vazgeçtiyse kırmızı hata gösterilmez; mağazaya ulaşılamıyorsa ne yapılacağı söylenir.
# "Çocuğunuz neler öğrenir?" yalnız tek bir laboratuvara uyar; Sonsuz Kazan satırı düz açıklamadır.
static func pack_blurb(p: String) -> String:
	if p == "all":
		return Loc.t("learn.all")
	return Loc.t("ui.learn_outcomes") + " " + Loc.t("learn." + p)


static func purchase_fail_key(reason: String) -> String:
	if reason == "cancelled":
		return ""
	if reason in ["not_connected", "unavailable"]:
		return "ui.store_offline"
	# StoreKit 2 hatası nedenini söylemez: en sık iki neden ağ ve Ekran Süresi'nde kapalı satın alma
	if reason == "app_store_error":
		return "ui.purchase_fail_ios"
	return "ui.purchase_fail"


func _on_purchase_failed(product_id: String, reason: String) -> void:
	_buying.erase(product_id)
	var key := purchase_fail_key(reason)
	if key != "":
		_flash(Loc.t(key), Color("c62828"))


# --------------------------------------------------------------- sıfırlama

# --------------------------------------------------------------- evde deneyin

func _build_experiments() -> void:
	var v := _section("🔬 " + Loc.t("ui.experiments"))
	_text(v, Loc.t("ui.experiments_note"), 20)
	var open: Array[Dictionary] = []
	var locked: Array[Dictionary] = []
	for e in GameData.experiments:
		if experiment_unlocked(e):
			open.append(e)
		else:
			locked.append(e)
	for e in open:
		var b := UI.text_button("%s  %s  +" % [e.icon, Loc.t("exp.%s.title" % e.id)], 24)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.name = "exp_" + String(e.id)
		v.add_child(b)
		var body := VBoxContainer.new()
		body.visible = false
		body.add_theme_constant_override("separation", 4)
		v.add_child(body)
		for part in ["need", "do", "why"]:
			var l := _text(body, "%s: %s" % [Loc.t("ui.exp_" + part), Loc.t("exp.%s.%s" % [e.id, part])], 21)
			l.add_theme_color_override("font_color", UI.INK.lightened(0.1 if part != "why" else 0.25))
		b.pressed.connect(_toggle_experiment.bind(b, body, e))
	for e in locked:
		var l := _text(v, "🔒  %s  %s — %s" % [e.icon, Loc.t("exp.%s.title" % e.id),
				Loc.f("ui.experiment_locked", {"item": GameData.icon(e.unlock) + " " + Loc.item_name(e.unlock)})], 20)
		l.add_theme_color_override("font_color", UI.INK.lightened(0.45))


static func experiment_unlocked(e: Dictionary) -> bool:
	var u: String = e.get("unlock", "")
	# Paketin temel öğesi (Fosil gibi) her zaman "bilinen" sayılır; paket alınmadan deneyi açılmaz.
	return u == "" or (Store.is_pack_owned(GameData.pack_of(u)) and SaveManager.is_known(u))


func _toggle_experiment(b: Button, body: Control, e: Dictionary) -> void:
	body.visible = not body.visible
	b.text = "%s  %s  %s" % [e.icon, Loc.t("exp.%s.title" % e.id), "–" if body.visible else "+"]
	if body.visible:
		await get_tree().process_frame
		_scroll.ensure_control_visible(body)


func _build_reset() -> void:
	var v := _section("♻️ " + Loc.t("ui.reset"))
	_reset_btn = UI.text_button(Loc.t("ui.reset_hold"), 24)
	_reset_btn.button_down.connect(func(): _reset_holding = true)
	_reset_btn.button_up.connect(_reset_release)
	v.add_child(_reset_btn)


func _process(delta: float) -> void:
	if not _reset_holding:
		return
	_reset_hold += delta
	_reset_btn.text = "%s  %d%%" % [Loc.t("ui.reset_hold"), int(clampf(_reset_hold / 3.0, 0.0, 1.0) * 100.0)]
	if _reset_hold >= 3.0:
		_reset_holding = false
		_reset_hold = 0.0
		SaveManager.reset_progress()
		_reset_btn.text = Loc.t("ui.reset_done")
		_flash(Loc.t("ui.reset_done"))


func _build_privacy() -> void:
	var v := _section("🛡️ " + Loc.t("ui.privacy_title"))
	_text(v, Loc.t("ui.privacy"))
	_text(v, "Fokurdi v%s — Güneş Labs / idilplay" % ProjectSettings.get_setting("application/config/version", "?"), 18)
	if UI.emoji_font():
		_text(v, "Emoji: Noto Color Emoji — SIL Open Font License 1.1", 16)
	var lb := UI.text_button("📜  %s  +" % Loc.t("ui.licenses"), 22)
	lb.name = "licenses_btn"
	lb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(lb)
	lb.pressed.connect(_toggle_licenses.bind(v, lb))


## Lisans metni (~80 KB) ilk açılışta kurulur; salt okunur, kendi içinde kayar.
func _toggle_licenses(v: VBoxContainer, b: Button) -> void:
	if _licenses == null:
		_licenses = TextEdit.new()
		_licenses.name = "licenses_text"
		_licenses.editable = false
		_licenses.virtual_keyboard_enabled = false
		_licenses.context_menu_enabled = false
		# Parmakla sürükleyince metin seçilmesin, kaysın (TextEdit dokunmayla kendisi kaymaz)
		_licenses.selecting_enabled = false
		_licenses.focus_mode = Control.FOCUS_NONE
		_licenses.gui_input.connect(_licenses_input)
		_licenses.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		_licenses.custom_minimum_size = Vector2(0, 520)
		var box := UI.box(Color("fffaf2"), 14, 2, Color("e7d8c8"))
		_licenses.add_theme_stylebox_override("normal", box)
		_licenses.add_theme_stylebox_override("read_only", box)
		_licenses.add_theme_color_override("font_readonly_color", UI.INK)
		_licenses.add_theme_font_size_override("font_size", 16)
		_licenses.text = Licenses.text()
		v.add_child(_licenses)
	else:
		_licenses.visible = not _licenses.visible
	b.text = "📜  %s  %s" % [Loc.t("ui.licenses"), "–" if _licenses.visible else "+"]
	if _licenses.visible:
		await get_tree().process_frame
		_scroll.ensure_control_visible(_licenses)


## Lisans metninde parmak sürüklemesi: kaydırma satır cinsinden (TextEdit yalnız görünen satırları çizer, 80 KB'ta da hızlı).
func _licenses_input(e: InputEvent) -> void:
	if e is InputEventScreenDrag:
		_licenses.scroll_vertical -= (e as InputEventScreenDrag).relative.y / maxf(_licenses.get_line_height(), 1.0)
		_licenses.accept_event()


func _extend() -> void:
	Settings.extend_today(15)
	_flash("✔ " + Loc.t("ui.extend"))


func _set_lang(l: String) -> void:
	Settings.set_language(l)
	main.goto("parent")


func _set_sfx(x: float) -> void:
	Settings.set_sfx_vol(x)
	Audio.play("tap")


func _reset_release() -> void:
	_reset_holding = false
	_reset_hold = 0.0
	if _reset_btn.text != Loc.t("ui.reset_done"):
		_reset_btn.text = Loc.t("ui.reset_hold")

# --------------------------------------------------------------- profiller

func _build_profiles() -> void:
	var v := _section("👧 " + Loc.t("ui.profiles"))
	_text(v, Loc.t("ui.profiles_note"), 20)
	for p in SaveManager.profiles():
		var id := String(p.id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		v.add_child(row)
		var av := UI.icon_button(p.avatar, 80, 46)
		av.pressed.connect(_cycle_avatar.bind(id))
		row.add_child(av)
		var sm := SaveManager.profile_summary(id)
		var st := UI.label(Loc.f("ui.profile_stats", {"n": sm.discovered, "s": sm.stars}), 24)
		st.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(st)
		if id == SaveManager.active_profile():
			row.add_child(UI.label("✔ " + Loc.t("ui.playing_now"), 22, Color("2e7d32")))
		else:
			var sw := UI.text_button(Loc.t("ui.switch_profile"), 22)
			sw.pressed.connect(_switch.bind(id))
			row.add_child(sw)
		if SaveManager.profiles().size() > 1:
			var del := HoldButton.new()
			del.label_text = "🗑️ " + Loc.t("ui.delete_profile_hold")
			del.add_theme_font_size_override("font_size", 20)
			del.held.connect(_delete.bind(id))
			row.add_child(del)
	if SaveManager.profiles().size() < SaveManager.MAX_PROFILES:
		var add := UI.text_button("➕ " + Loc.t("ui.add_profile"), 24)
		add.pressed.connect(_add_profile)
		v.add_child(add)


func _cycle_avatar(id: String) -> void:
	var cur := String(SaveManager.profile(id).get("avatar", ""))
	var i := SaveManager.AVATARS.find(cur)
	for k in SaveManager.AVATARS.size():
		var cand: String = SaveManager.AVATARS[(i + 1 + k) % SaveManager.AVATARS.size()]
		var taken := false
		for p in SaveManager.profiles():
			if p.avatar == cand and p.id != id:
				taken = true
		if not taken:
			SaveManager.set_avatar(id, cand)
			break
	main.goto("parent")


func _switch(id: String) -> void:
	SaveManager.switch_profile(id)
	main.goto("parent")


func _delete(id: String) -> void:
	SaveManager.delete_profile(id)
	main.goto("parent")


func _add_profile() -> void:
	SaveManager.add_profile()
	main.goto("parent")
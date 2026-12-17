class_name ColorScreen
extends Control
## Renk Kazanı: Ressam Kedi belirli renkte iksir ister; çocuk damla şişelerine dokunarak karıştırır.
## Damla sayısı tonu değiştirir (2 kırmızı + 1 sarı = kırmızımsı turuncu).

var main: Main
var params: Dictionary = {}

var drops: Dictionary = {"R": 0, "Y": 0, "B": 0, "W": 0, "K": 0}
var order: Dictionary = {}
var _fok: Fokurdi
var _target_swatch: Control
var _target_name: Label
var _target_stars: Label
var _mine_swatch: Control
var _dots: HBoxContainer
var _bottles: HBoxContainer
var _bubble: SpeechBubble
var _cat: Label
var _busy := false
var _in_flight := 0  # havada (kazana düşmekte) olan damlalar
var _hand: Label
var _hand_tw: Tween
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	var back := UI.icon_button("⬅️")
	back.position = Vector2(18, 14)
	back.pressed.connect(func(): main.goto("lab"))
	add_child(back)

	# Ressam Kedi + istek balonu
	var cat_box := VBoxContainer.new()
	cat_box.name = "CatBox"
	cat_box.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(cat_box)
	var req := PanelContainer.new()
	req.add_theme_stylebox_override("panel", UI.box(Color.WHITE, 30, 4, Color("e7c9a9")))
	cat_box.add_child(req)
	var rv := VBoxContainer.new()
	rv.alignment = BoxContainer.ALIGNMENT_CENTER
	req.add_child(rv)
	var sw_holder := HBoxContainer.new()
	sw_holder.alignment = BoxContainer.ALIGNMENT_CENTER
	sw_holder.add_theme_constant_override("separation", 10)
	rv.add_child(sw_holder)
	_target_swatch = Control.new()
	_target_swatch.custom_minimum_size = Vector2(140, 140)
	_target_swatch.draw.connect(_draw_swatch)
	sw_holder.add_child(_target_swatch)
	# Karşılaştırma için çocuğun şu anki rengi (küçük daire + kazan ikonu)
	var mine_box := VBoxContainer.new()
	mine_box.alignment = BoxContainer.ALIGNMENT_CENTER
	sw_holder.add_child(mine_box)
	_mine_swatch = Control.new()
	_mine_swatch.custom_minimum_size = Vector2(80, 80)
	_mine_swatch.draw.connect(_draw_mine)
	mine_box.add_child(_mine_swatch)
	mine_box.add_child(UI.emoji_label("🫕", 30))
	_target_name = UI.label("", 28)
	_target_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_target_name)
	_target_stars = UI.label("", 24)
	_target_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_target_stars)
	_cat = UI.emoji_label(GameData.customers.get("cat", {}).get("icon", "🐱"), 150)
	_cat.custom_minimum_size = Vector2(200, 180)
	UI.set_art(_cat, "customers", "cat", _cat.text)
	cat_box.add_child(_cat)

	_fok = Fokurdi.new()
	add_child(_fok)
	_fok.hat_id = SaveManager.equipped_hat()

	_dots = HBoxContainer.new()
	_dots.alignment = BoxContainer.ALIGNMENT_CENTER
	_dots.add_theme_constant_override("separation", 6)
	add_child(_dots)

	_bottles = HBoxContainer.new()
	_bottles.alignment = BoxContainer.ALIGNMENT_CENTER
	_bottles.add_theme_constant_override("separation", 22)
	add_child(_bottles)
	for k in ColorMixer.DROPS:
		_bottles.add_child(_bottle(k))
	var empty := UI.icon_button("🫗", 110, 54)
	empty.pressed.connect(_empty)
	_bottles.add_child(empty)

	_bubble = SpeechBubble.new()
	_bubble.speaker = _fok
	add_child(_bubble)
	resized.connect(_layout)
	await get_tree().process_frame
	_layout()
	_next_order(0.2)


func _layout() -> void:
	var w := size.x
	var h := size.y
	var cb: Control = get_node("CatBox")
	cb.reset_size()
	cb.position = Vector2(w - cb.size.x - 40, 40)
	_fok.position = Vector2((w - 300) * 0.5 - _fok.size.x / 2.0, h - 200 - _fok.size.y)
	_fok.reset_base()
	_bottles.reset_size()
	_bottles.position = Vector2((w - _bottles.size.x) / 2.0, h - 150)
	_dots.reset_size()
	_dots.position = Vector2(_fok.position.x + _fok.size.x / 2.0 - _dots.size.x / 2.0, _fok.position.y - 40)
	_bubble.position = Vector2(_fok.position.x - 120, 40)


func _bottle(k: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(110, 110)
	b.focus_mode = Control.FOCUS_NONE
	var col: Color = ColorMixer.DROP_COLORS[k]
	b.add_theme_stylebox_override("normal", UI.box(col, 55, 6, col.darkened(0.3)))
	b.add_theme_stylebox_override("hover", UI.box(col.lightened(0.08), 55, 6, col.darkened(0.3)))
	b.add_theme_stylebox_override("pressed", UI.box(col.darkened(0.1), 55, 8, col.darkened(0.45)))
	b.pressed.connect(_add_drop.bind(k, b))
	# Nesne açık bir diskin üstünde: kendi renginde (🐈‍⬛ siyahta) kaybolmasın; renk dış halkada kalır.
	var disc := Control.new()
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	disc.draw.connect(func(): disc.draw_circle(disc.size / 2.0, 37.0, Color(1, 0.98, 0.95, 0.95)))
	b.add_child(disc)
	var icon := UI.emoji_label(ColorMixer.DROP_ICONS[k], 50)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(icon)
	return b


func _draw_swatch() -> void:
	var c := _target_swatch.custom_minimum_size / 2.0
	var col := ColorMixer.mix(order.get("drops", {})) if not order.is_empty() else Color.WHITE
	_target_swatch.draw_circle(c + Vector2(0, 4), 64, Color(0, 0, 0, 0.1))
	_target_swatch.draw_circle(c, 62, col)
	_target_swatch.draw_circle(c + Vector2(-20, -22), 14, Color(1, 1, 1, 0.45))


func _redraw_dots() -> void:
	if _mine_swatch:
		_mine_swatch.queue_redraw()
	for c in _dots.get_children():
		c.queue_free()
	for k in ColorMixer.DROPS:
		for i in int(drops[k]):
			var d := Control.new()
			d.custom_minimum_size = Vector2(26, 26)
			var col: Color = ColorMixer.DROP_COLORS[k]
			d.draw.connect(_draw_dot.bind(d, col))
			_dots.add_child(d)
	_dots.reset_size()
	_layout()


func _add_drop(k: String, bottle: Control) -> void:
	if _busy or order.is_empty():
		return
	# Hızlı dokunuşlarda havadaki damlalar da sayılır; yoksa sınır aşılır.
	if ColorMixer.total(drops) + _in_flight >= ColorMixer.MAX_DROPS:
		UI.wobble(_fok, 0.06)
		Audio.play("wrong")
		return
	_in_flight += 1
	var for_order := order
	Audio.play("drop", 0.9 + _rng.randf() * 0.2)
	Audio.say("drop." + k)
	# Damla şişeden kazana düşer
	var dl := UI.emoji_label("💧", 44)
	dl.modulate = ColorMixer.DROP_COLORS[k]
	dl.size = Vector2(60, 60)
	add_child(dl)
	dl.position = bottle.get_global_rect().get_center() - get_global_transform().origin - dl.size / 2.0
	var to := _fok.mouth_global() - get_global_transform().origin - dl.size / 2.0
	var tw := dl.create_tween()
	tw.tween_property(dl, "position", to, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(dl.queue_free)
	await tw.finished
	_in_flight -= 1
	# Sipariş bu damla havadayken tamamlandıysa (ya da değiştiyse) damla yeni karışıma sayılmaz:
	# aynı sipariş iki kez ödüllenmesin, sonraki sipariş atlanmasın. Çocuk başka ekrana geçtiyse de sayılmaz.
	if _busy or not is_same(order, for_order) or _leaving():
		return
	drops[k] = int(drops[k]) + 1
	_update_hand_hint()
	Audio.play("blup")
	_fok.set_liquid(ColorMixer.mix(drops))
	_redraw_dots()
	_check()


func _empty() -> void:
	if _busy:
		return
	for k in drops:
		drops[k] = 0
	_fok.set_liquid(ColorMixer.mix(drops))
	_fok.play(Fokurdi.State.KNOWN)
	Audio.play("whoosh")
	_redraw_dots()


func _check() -> void:
	var cur := ColorMixer.mix(drops)
	var target := ColorMixer.mix(order.drops)
	var d := ColorMixer.distance(cur, target)
	if d <= float(order.tolerance):
		_success()
	elif d <= float(order.tolerance) * 2.2 and ColorMixer.total(drops) >= ColorMixer.total(order.drops):
		_bubble.say(Loc.t("ui.color_close"), 1.5)
		Audio.say("ui.color_close")


func _success() -> void:
	_busy = true
	_fok.play(Fokurdi.State.DISCOVER)
	Audio.play("discover")
	_bubble.say(Loc.t("ui.color_ok") + "  " + "🌟".repeat(int(order.stars)), 2.5)
	Audio.say("ui.color_ok")
	UI.wobble(_cat, 0.15)
	if not order.get("repeat", false) and not SaveManager.data.color_done.has(order.id):
		SaveManager.data.color_done.append(order.id)
	SaveManager.data.active_color_order = ""
	SaveManager.add_stars(int(order.stars))
	if not SaveManager.data.badges.has("color_tutorial"):
		SaveManager.data.badges.append("color_tutorial")
		SaveManager.mark_dirty()
	_stop_hand()
	await get_tree().create_timer(2.2).timeout
	for k in drops:
		drops[k] = 0
	_fok.set_liquid(ColorMixer.mix(drops))
	_redraw_dots()
	_busy = false
	_next_order(0.3)


func _next_order(delay: float) -> void:
	await get_tree().create_timer(delay).timeout
	if _leaving():
		return  # sipariş bir sonraki girişte seçilir
	var done: Array = SaveManager.data.color_done
	var next: Dictionary = {}
	var active: String = SaveManager.data.active_color_order
	if active != "":
		next = GameData.color_order(active)
	if next.is_empty():
		for o in GameData.color_orders:
			if not done.has(o.id):
				next = o
				break
	if next.is_empty():
		var o: Dictionary = GameData.color_orders[_rng.randi_range(0, GameData.color_orders.size() - 1)].duplicate()
		o["stars"] = 1
		o["repeat"] = true
		next = o
		if done.size() == GameData.color_orders.size() and not SaveManager.data.badges.has("complete_color"):
			SaveManager.data.badges.append("complete_color")
			SaveManager.mark_dirty()
			_bubble.say(Loc.t("ui.color_all_done"), 3.0)
			Audio.say_after("ui.color_all_done")
	order = next
	SaveManager.data.active_color_order = "" if order.get("repeat", false) else String(order.id)
	SaveManager.mark_dirty()
	_target_name.text = Loc.t("color." + String(order.id))
	_target_stars.text = "🌟".repeat(int(order.stars))
	_target_swatch.queue_redraw()
	UI.pop_in(_target_swatch.get_parent().get_parent().get_parent(), 0.3)
	Audio.play("pop")
	if not SaveManager.data.badges.has("color_tutorial"):
		_show_hand_hint()


## Ekran kapanıyor mu? Main.goto eski ekranı kare sonunda siler; o karede biten bir bekleme kayda yazmamalı
## (LabScreen._leaving ile aynı kural: çocuğun görmediği kutlamayla yıldız ve sipariş verilmez).
func _leaving() -> bool:
	return not is_inside_tree() or is_queued_for_deletion()


func _draw_dot(d: Control, col: Color) -> void:
	d.draw_circle(Vector2(13, 13), 11, col)
	d.draw_arc(Vector2(13, 13), 11, 0, TAU, 20, col.darkened(0.35), 2.0, true)

func _draw_mine() -> void:
	var c := _mine_swatch.custom_minimum_size / 2.0
	_mine_swatch.draw_circle(c + Vector2(0, 3), 36, Color(0, 0, 0, 0.1))
	_mine_swatch.draw_circle(c, 34, ColorMixer.mix(drops))
	_mine_swatch.draw_arc(c, 34, 0, TAU, 32, Color(0, 0, 0, 0.12), 2.0, true)

# ------------------------------------------------ ilk giriş öğretici eli

## Hedef tariften henüz eksik olan ilk damlanın şişesini gösterir.
func _next_needed_drop() -> String:
	for k in ColorMixer.DROPS:
		if int(drops.get(k, 0)) < int(order.get("drops", {}).get(k, 0)):
			return k
	return ""


func _show_hand_hint() -> void:
	if _hand == null:
		_hand = UI.emoji_label("👆", 76)
		_hand.size = Vector2(100, 100)
		add_child(_hand)
	_update_hand_hint()


func _update_hand_hint() -> void:
	if _hand == null:
		return
	var k := _next_needed_drop()
	if k == "":
		_stop_hand()
		return
	var bottle: Control = _bottles.get_child(ColorMixer.DROPS.find(k))
	var origin := get_global_transform().origin
	var target := bottle.get_global_rect().get_center() - origin + Vector2(-20, 10)
	if _hand_tw and _hand_tw.is_valid():
		_hand_tw.kill()
	_hand.visible = true
	_hand.position = target
	_hand_tw = _hand.create_tween().set_loops()
	_hand_tw.tween_property(_hand, "position:y", target.y - 24, 0.4).set_trans(Tween.TRANS_SINE)
	_hand_tw.tween_property(_hand, "position:y", target.y, 0.4).set_trans(Tween.TRANS_SINE)


func _stop_hand() -> void:
	if _hand_tw and _hand_tw.is_valid():
		_hand_tw.kill()
	if _hand:
		_hand.visible = false
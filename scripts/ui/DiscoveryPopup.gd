class_name DiscoveryPopup
extends Overlay
## KEŞİF kartı: büyük ikon, sesli isim, ℹ️ bilgi kartı. Bilgi modu (kitaptan) tarifi de gösterir.

var item_id := ""
var info_mode := false
var _fact: Label
var _rays: Control
var _t := 0.0
var _auto_close := 0.0
var _hero: Control
var _hero_size := 0

const HERO_SIZE := 230
const HERO_MIN := 110


func build() -> void:
	var big := GameData.is_big(item_id)
	panel.add_theme_stylebox_override("panel", UI.box(UI.CREAM, 36, 8 if big else 4, UI.GOLD if big else UI.COPPER.lightened(0.3)))
	panel.custom_minimum_size = Vector2(560, 0)
	_rays = Control.new()
	_rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rays.draw.connect(_draw_rays)
	body.add_child(_rays)
	_set_hero(HERO_SIZE)
	var name_lbl := UI.label(Loc.item_name(item_id), 54, UI.INK)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.custom_minimum_size.x = 500
	UI.fit_label(name_lbl, 500, 1, 34)
	body.add_child(name_lbl)
	if Settings.bilingual():
		var other := UI.label(Loc.item_name(item_id, "en" if Loc.lang == "tr" else "tr"), 32, UI.COPPER_DARK)
		other.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		other.custom_minimum_size.x = 500
		UI.fit_label(other, 500, 1, 22)
		body.add_child(other)
	if info_mode:
		_add_recipes()
	_fact = UI.label(Loc.fact(item_id), 28, UI.INK.lightened(0.15))
	_fact.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fact.custom_minimum_size.x = 500
	_fact.visible = info_mode
	body.add_child(_fact)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	body.add_child(row)
	if Loc.fact(item_id) != "":
		var info := UI.icon_button("ℹ️")
		info.pressed.connect(_show_fact)
		row.add_child(info)
	var say := UI.icon_button("🔊")
	say.pressed.connect(func(): Audio.say(item_id))
	row.add_child(say)
	var ok := UI.icon_button("✔️")
	ok.pressed.connect(close)
	row.add_child(ok)
	# Yeni keşifte önce "FOKUR-DU!", sonra öğenin adı
	if info_mode:
		Audio.say(item_id)
	else:
		Audio.say_seq(["ui.discover", item_id])
	_auto_close = 0.0 if info_mode else (6.0 if big else 4.5)


func _add_recipes() -> void:
	for r in GameData.recipes_by_result.get(item_id, []):
		var known_a := SaveManager.is_known(r.a)
		var known_b := SaveManager.is_known(r.b)
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 10)
		h.add_child(ItemIcon.make(r.a, 72, not known_a))
		h.add_child(UI.label("+", 40))
		h.add_child(ItemIcon.make(r.b, 72, not known_b))
		h.add_child(UI.label("=", 40))
		h.add_child(ItemIcon.make(item_id, 72))
		body.add_child(h)


func _show_fact() -> void:
	_fact.visible = true
	_auto_close = 0.0
	Audio.say("fact." + item_id)
	await get_tree().process_frame
	if is_inside_tree():
		fit_height()


## Büyük ikon (ışınların ortasında). Boyutu değişince ışınlar da ona göre çizilir.
func _set_hero(s: int) -> void:
	if _hero:
		_rays.remove_child(_hero)
		_hero.queue_free()
	_hero_size = s
	_hero = ItemIcon.make(item_id, s)
	_rays.add_child(_hero)
	_hero.position = Vector2(150 - s / 2.0, 15)
	_rays.custom_minimum_size = Vector2(300, s + 30)
	_rays.queue_redraw()


func _before_show() -> void:
	fit_height()


## Kart ekrandan uzunsa (iki tarif, iki dilli ad, uzun bilgi metni) büyük ikon gerektiği kadar küçülür.
func fit_height() -> void:
	var over := panel.get_combined_minimum_size().y - (get_viewport_rect().size.y - 12.0)
	if over > 0.0 and _hero_size > HERO_MIN:
		_set_hero(maxi(HERO_MIN, _hero_size - ceili(over)))


func _process(delta: float) -> void:
	_t += delta
	_rays.queue_redraw()
	if _auto_close > 0.0:
		_auto_close -= delta
		if _auto_close <= 0.0:
			close()


func _draw_rays() -> void:
	var c := Vector2(150, _rays.size.y / 2.0)
	var n := 12
	for i in n:
		var a := _t * 0.6 + TAU * i / n
		var p1 := c + Vector2(cos(a - 0.12), sin(a - 0.12)) * 300.0
		var p2 := c + Vector2(cos(a + 0.12), sin(a + 0.12)) * 300.0
		_rays.draw_colored_polygon(PackedVector2Array([c, p1, p2]), Color(1.0, 0.85, 0.4, 0.18))
	_rays.draw_circle(c, (_rays.size.y - 30.0) / 2.0 + 10.0,Color(1, 0.95, 0.8, 0.6))

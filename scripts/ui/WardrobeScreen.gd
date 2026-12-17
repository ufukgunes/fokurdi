class_name WardrobeScreen
extends Control
## Fokurdi Gardırobu: oyunda kazanılan yıldızlarla şapka açılır. Yıldızlar asla satılmaz.

var main: Main
var params: Dictionary = {}
var _fok: Fokurdi
var _stars: Label
var _grid: GridContainer
var _bubble: SpeechBubble

const CARD := Vector2(150, 160)
const SEP := 16.0
## Izgara Fokurdi'nin sağında, yıldız sayacının altında kalır
const GRID_TOP := 96.0
const MARGIN := 14.0


func _ready() -> void:
	var back := UI.icon_button("⬅️")
	back.position = Vector2(18, 14)
	back.pressed.connect(func(): main.goto("lab"))
	add_child(back)
	_stars = UI.label("", 40)
	add_child(_stars)
	_fok = Fokurdi.new()
	add_child(_fok)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", int(SEP))
	_grid.add_theme_constant_override("v_separation", int(SEP))
	add_child(_grid)
	_bubble = SpeechBubble.new()
	add_child(_bubble)
	resized.connect(_layout)
	_refresh()
	await get_tree().process_frame
	_layout()


func _layout() -> void:
	_stars.position = Vector2(size.x - 220, 26)
	_fok.position = Vector2(size.x * 0.24 - _fok.size.x / 2.0, size.y * 0.5 - _fok.size.y / 2.0 + 30)
	_fok.reset_base()
	_fit_grid()
	_bubble.position = Vector2(_fok.position.x, 40)


## Paketler geldikçe şapkalar çoğalır (üç öneriyle 13): ızgara ekrandan taşmaz, yıldız sayacının altına girmez.
## Sığmazsa bütünüyle küçülür; kartlar yine dokunma boyutunun çok üstünde kalır.
func _fit_grid() -> void:
	var left := size.x * 0.48
	var area := Vector2(size.x - MARGIN - left, size.y - MARGIN - GRID_TOP)
	var n := 0
	for c in _grid.get_children():
		if not c.is_queued_for_deletion():
			n += 1
	var s := UI.fit_grid(_grid, n, CARD, SEP, area)
	var h := _grid.size.y * s
	_grid.position = Vector2(left, clampf((size.y - h) / 2.0 + 20.0, GRID_TOP, size.y - MARGIN - h))


func _refresh() -> void:
	_stars.text = "🌟 %d" % SaveManager.stars()
	_fok.hat_id = SaveManager.equipped_hat()
	for c in _grid.get_children():
		c.queue_free()
	for h in GameData.wardrobe:
		if h.pack != "" and GameData.packs.get(h.pack, {}).get("status", "") == "soon":
			continue  # satışta olmayan paketin kostümü gösterilmez
		_grid.add_child(_card(h))


func _card(h: Dictionary) -> Control:
	var owned: bool = SaveManager.owns_hat(h.id) or (h.pack != "" and Store.is_pack_owned(h.pack))
	var equipped: bool = SaveManager.equipped_hat() == h.id
	var b := Button.new()
	b.custom_minimum_size = CARD
	b.focus_mode = Control.FOCUS_NONE
	var border := UI.GOLD if equipped else UI.COPPER.lightened(0.3)
	b.add_theme_stylebox_override("normal", UI.box(Color("fffaf2"), 28, 6 if equipped else 3, border))
	b.add_theme_stylebox_override("hover", UI.box(Color("fff2df"), 28, 6 if equipped else 3, border))
	b.add_theme_stylebox_override("pressed", UI.box(Color("ffe2c2"), 28, 6, UI.COPPER))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var ic := UI.emoji_label(h.icon, 70)
	UI.set_art(ic, "hats", String(h.id), h.icon)
	if not owned:
		ic.modulate = Color(1, 1, 1, 0.55)
	v.add_child(ic)
	var tag := ""
	if equipped:
		tag = "✔️"
	elif owned:
		tag = ""
	elif h.pack != "":
		tag = "🔒 " + GameData.packs.get(h.pack, {}).get("icon", "")
	elif int(h.cost) < 0:
		tag = "🏆"
	else:
		tag = "🌟 %d" % int(h.cost)
	var l := UI.label(tag, 26, UI.COPPER_DARK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	b.pressed.connect(_on_card.bind(h))
	return b


func _on_card(h: Dictionary) -> void:
	Audio.play("tap")
	var owned: bool = SaveManager.owns_hat(h.id) or (h.pack != "" and Store.is_pack_owned(h.pack))
	if owned:
		SaveManager.give_hat(h.id)
		SaveManager.equip_hat("" if SaveManager.equipped_hat() == h.id else String(h.id))
		_fok.play(Fokurdi.State.KNOWN)
	elif h.pack != "" or int(h.cost) < 0:
		UI.wobble(_fok, 0.05)
		_bubble.say(Loc.t("hat." + String(h.id)), 1.6)
		return
	elif SaveManager.spend_stars(int(h.cost)):
		SaveManager.give_hat(h.id)
		SaveManager.equip_hat(h.id)
		_fok.play(Fokurdi.State.HAPPY)
		Audio.play("star")
	else:
		_fok.play(Fokurdi.State.HUNGRY)
		_bubble.say(Loc.t("ui.not_enough_stars"), 2.0)
		Audio.say("ui.not_enough_stars")
		return
	_refresh()

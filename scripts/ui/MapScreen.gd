class_name MapScreen
extends Control
## Harita: laboratuvar kapıları. Kilitliler "Yakında"/kilitli görünür; asla yanıp sönen "AL!" yok.

var main: Main
var params: Dictionary = {}
var _bubble: SpeechBubble
var _grid: GridContainer

const TILE := Vector2(250, 220)
const SEP := 22.0


func _ready() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18; root.offset_right = -18; root.offset_top = 14; root.offset_bottom = -14
	root.add_theme_constant_override("separation", 16)
	add_child(root)
	var top := HBoxContainer.new()
	root.add_child(top)
	var back := UI.icon_button("⬅️")
	back.pressed.connect(func(): main.goto("lab"))
	top.add_child(back)
	var title := UI.label("🗺️", 56)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(title)
	top.add_child(Control.new())

	# Kapılar kapsayıcısız bir alanda: paketler çoğalınca (dokuzuncusu üçüncü sıra açardı) ızgara ölçeklenip sığar
	var area := Control.new()
	area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(area)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", int(SEP))
	_grid.add_theme_constant_override("v_separation", int(SEP))
	area.add_child(_grid)
	for p in GameData.pack_ids:
		_grid.add_child(_tile(p))
	area.resized.connect(_fit_grid.bind(area))
	_bubble = SpeechBubble.new()
	add_child(_bubble)
	_bubble.position = Vector2(420, 120)


func _fit_grid(area: Control) -> void:
	if area.size.x <= 0.0 or area.size.y <= 0.0:
		return  # henüz yerleşmedi
	var s := UI.fit_grid(_grid, _grid.get_child_count(), TILE, SEP, area.size)
	_grid.position = ((area.size - _grid.size * s) / 2.0).floor()


func _preview_open() -> bool:
	return SaveManager.data.badges.has("map_preview")


func _tile(p: String) -> Control:
	var info: Dictionary = GameData.packs[p]
	var status: String = info.status
	var owned := Store.is_pack_owned(p)
	var b := Button.new()
	b.custom_minimum_size = TILE
	b.focus_mode = Control.FOCUS_NONE
	var bg := Color("fffaf2") if status != "soon" else Color("f1e6da")
	b.add_theme_stylebox_override("normal", UI.box(bg, 34, 5, UI.COPPER.lightened(0.3)))
	b.add_theme_stylebox_override("hover", UI.box(bg.darkened(0.03), 34, 5, UI.COPPER))
	b.add_theme_stylebox_override("pressed", UI.box(bg.darkened(0.08), 34, 5, UI.COPPER))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var ic := UI.emoji_label(info.icon, 92)
	if status == "soon" or (status == "paid" and not owned and not _preview_open()):
		ic.modulate = Color(0.3, 0.22, 0.18, 0.75)
	v.add_child(ic)
	var name_lbl := UI.label(Loc.t("pack." + p), 22)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.custom_minimum_size.x = 220
	# Uzun adlar ("Okyanus Laboratuvarı") kutunun kenarına değmesin: tek satıra sığana kadar küçült
	UI.fit_label(name_lbl, 220, 1, 16)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(name_lbl)
	var badge := ""
	if status == "soon":
		badge = "⏳ " + Loc.t("ui.coming_soon")
	elif status == "paid" and not owned:
		badge = "🔒"
	elif p in GameData.lab_packs():
		badge = "%d / %d" % [SaveManager.discovered_count(p), GameData.discoverable_in_pack(p).size()]
	elif p == "color":
		badge = "%d / %d" % [SaveManager.data.color_done.size(), GameData.color_orders.size()]
	var bl := UI.label(badge, 22, UI.COPPER_DARK)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(bl)
	b.pressed.connect(_on_tile.bind(p, b))
	return b


func _on_tile(p: String, tile: Control) -> void:
	Audio.play("tap")
	var status: String = GameData.packs[p].status
	if p == "color":
		main.goto("color")
	elif status == "free":
		main.goto("lab", {"pack": p})
	elif status == "soon":
		UI.wobble(tile, 0.05)
		_bubble.say(Loc.t("ui.coming_soon") + " ⏳", 1.8)
	elif Store.is_pack_owned(p):
		main.goto("lab", {"pack": p})
	elif not _preview_open():
		UI.wobble(tile, 0.05)
		_bubble.say(Loc.t("ui.more_discoveries"), 2.5)
		Audio.say("ui.more_discoveries")
	else:
		main.show_call_adult(p)


func on_purchase(_pid: String) -> void:
	main.goto("map")

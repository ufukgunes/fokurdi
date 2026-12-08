class_name ItemIcon
extends Control
## Bir öğenin görseli: kategori renginde daire + ikon. Gölge (siluet) modunu destekler.
## Son çizimler gelince burada emoji yerine art/items/<id>.png kullanılır.

var item_id: String = ""
var silhouette := false:
	set(v):
		silhouette = v
		_refresh()
var show_bg := true
var ring_color := Color.TRANSPARENT

var _label: Label
var _tex: TextureRect


static func make(id: String, px: float, shadow: bool = false) -> ItemIcon:
	var ic := ItemIcon.new()
	ic.item_id = id
	ic.custom_minimum_size = Vector2(px, px)
	ic.size = Vector2(px, px)
	ic.silhouette = shadow
	return ic


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art := "res://art/items/%s.png" % item_id
	if ResourceLoader.exists(art):
		_tex = TextureRect.new()
		_tex.texture = load(art)
		_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		_tex.offset_left = 8; _tex.offset_top = 8; _tex.offset_right = -8; _tex.offset_bottom = -8
		_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_tex)
	else:
		_label = UI.emoji_label(GameData.icon(item_id), int(custom_minimum_size.x * 0.56))
		_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_label)
	_refresh()
	resized.connect(queue_redraw)


func set_item(id: String) -> void:
	item_id = id
	if _label:
		_label.text = GameData.icon(id)
	_refresh()


func _refresh() -> void:
	var target: CanvasItem = _label if _label else _tex
	if target:
		target.modulate = Color(0.16, 0.1, 0.08, 0.92) if silhouette else Color.WHITE
	queue_redraw()


func _draw() -> void:
	if not show_bg:
		return
	var r := minf(size.x, size.y) / 2.0
	var c := size / 2.0
	var col := Color("e8e0d8") if silhouette else UI.category_color(GameData.item(item_id).get("category", ""))
	draw_circle(c + Vector2(0, 3), r - 2, Color(0, 0, 0, 0.08))
	draw_circle(c, r - 3, col)
	if ring_color.a > 0.0:
		draw_arc(c, r - 3, 0, TAU, 48, ring_color, 5.0, true)
	elif GameData.is_big(item_id) and not silhouette:
		draw_arc(c, r - 3, 0, TAU, 48, UI.GOLD, 4.0, true)

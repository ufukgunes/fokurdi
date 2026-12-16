class_name ItemIcon
extends Control
## Bir öğenin görseli: kategori renginde daire + ikon. Gölge (siluet) modunu destekler.
## Son çizimler gelince burada emoji yerine art/items/<id>.png kullanılır.
## Emoji, Label düğümü yerine doğrudan _draw içinde çizilir: kitap/raf yüzlerce ikon kurar ve
## emoji Label'ı (yedek yazı tipi araması + yerleşim) ~6 kat yavaştır (tools/Perf.tscn).

const SILHOUETTE := Color(0.16, 0.1, 0.08, 0.92)
const EMOJI_SCALE := 0.56

var item_id: String = ""
var silhouette := false:
	set(v):
		silhouette = v
		_refresh()
var show_bg := true
var ring_color := Color.TRANSPARENT

var _tex: TextureRect
var _glyph: _Glyph


static func make(id: String, px: float, shadow: bool = false) -> ItemIcon:
	var ic := ItemIcon.new()
	ic.item_id = id
	ic.custom_minimum_size = Vector2(px, px)
	ic.size = Vector2(px, px)
	ic.silhouette = shadow
	return ic


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	resized.connect(queue_redraw)


static func art_path(id: String) -> String:
	return "res://art/items/%s.png" % id


## Çizim varsa resim, yoksa emoji alt düğümü. Öğe değişince yeniden kurulur: çizimler parça parça gelirken
## bir öğenin resmi, ötekinin emojisi olabilir.
func _build() -> void:
	for n in [_tex, _glyph]:
		if n:
			n.queue_free()
	_tex = null
	_glyph = null
	var art := art_path(item_id)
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
		# Siluet için modulate gerekir (renkli emojiye çizim rengi uygulanmaz): hafif alt düğüm.
		_glyph = _Glyph.new()
		_glyph.set_anchors_preset(Control.PRESET_FULL_RECT)
		_glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_glyph)
	_refresh()


func set_item(id: String) -> void:
	item_id = id
	if is_inside_tree():
		_build()
	else:
		_refresh()


func _refresh() -> void:
	var target: CanvasItem = _tex if _tex else _glyph
	if target:
		target.modulate = SILHOUETTE if silhouette else Color.WHITE
	if _glyph:
		_glyph.text = GameData.icon(item_id)
		_glyph.queue_redraw()
	queue_redraw()


func _draw() -> void:
	var r := minf(size.x, size.y) / 2.0
	var c := size / 2.0
	if show_bg:
		var col := Color("e8e0d8") if silhouette else UI.category_color(GameData.item(item_id).get("category", ""))
		draw_circle(c + Vector2(0, 3), r - 2, Color(0, 0, 0, 0.08))
		draw_circle(c, r - 3, col)
		if ring_color.a > 0.0:
			draw_arc(c, r - 3, 0, TAU, 48, ring_color, 5.0, true)
		elif GameData.is_big(item_id) and not silhouette:
			draw_arc(c, r - 3, 0, TAU, 48, UI.GOLD, 4.0, true)


## Emojiyi Label olmadan çizer (yazı tipi şekillendirme önbelleğini kullanır).
class _Glyph extends Control:
	var text := ""

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		var fs := int(minf(size.x, size.y) * ItemIcon.EMOJI_SCALE)
		var f := get_theme_default_font()
		var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var base_y := size.y / 2.0 + (f.get_ascent(fs) - f.get_descent(fs)) / 2.0
		draw_string(f, Vector2(size.x / 2.0 - w / 2.0, base_y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)

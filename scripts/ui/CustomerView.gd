class_name CustomerView
extends Control
## Dükkan kapısındaki müşteri: resimli istek balonu + bırakma alanı.

signal item_delivered(id: String)

var order: Dictionary = {}
var _door: Control
var _body: Label
var _bubble: PanelContainer
var _want_icon: ItemIcon
var _want_holder: Control
var _stars: Label
var _drop: DropZone


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_door = Control.new()
	_door.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_door.set_anchors_preset(Control.PRESET_FULL_RECT)
	_door.draw.connect(_draw_door)
	add_child(_door)
	_body = UI.emoji_label("", 150)
	_body.size = Vector2(220, 200)
	add_child(_body)
	_bubble = PanelContainer.new()
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.add_theme_stylebox_override("panel", UI.box(Color.WHITE, 30, 4, Color("e7c9a9")))
	add_child(_bubble)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_bubble.add_child(v)
	_want_holder = CenterContainer.new()
	_want_holder.custom_minimum_size = Vector2(110, 110)
	v.add_child(_want_holder)
	_stars = UI.label("", 26, UI.COPPER_DARK)
	_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_stars)
	_drop = DropZone.new()
	_drop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_drop.accepts = func(d): return not order.is_empty() and d.get("type", "") == "item"
	_drop.dropped.connect(func(d, _p): item_delivered.emit(d.id))
	_drop.hover_changed.connect(_on_hover)
	add_child(_drop)
	resized.connect(_layout)
	_layout()
	_set_visible_customer(false)


func _layout() -> void:
	_body.position = Vector2((size.x - _body.size.x) / 2.0, size.y - _body.size.y - 20)
	_bubble.reset_size()
	_bubble.position = Vector2((size.x - _bubble.size.x) / 2.0, 10)
	_door.queue_redraw()


func _draw_door() -> void:
	# Dükkan kapısı (arka plan)
	var w := size.x * 0.82
	var h := size.y * 0.78
	var r := Rect2((size.x - w) / 2.0, size.y - h, w, h)
	_door.draw_style_box(UI.box(Color("b97a4c"), 40, 8, Color("8e5530")), r)
	_door.draw_style_box(UI.box(Color("fde7c7"), 30, 0), r.grow(-18))
	_door.draw_circle(Vector2(r.end.x - 34, r.get_center().y + 20), 9, Color("8e5530"))


func has_order() -> bool:
	return not order.is_empty()


func wants() -> String:
	return order.get("wants", "")


func arrive(o: Dictionary) -> void:
	order = o
	var cust: Dictionary = GameData.customers.get(o.customer, {})
	UI.set_art(_body, "customers", String(o.customer), cust.get("icon", "🙂"))
	for c in _want_holder.get_children():
		c.queue_free()
	_want_icon = ItemIcon.make(o.wants, 104, not SaveManager.is_known(o.wants))
	_want_holder.add_child(_want_icon)
	_stars.text = "🌟".repeat(int(o.stars))
	_set_visible_customer(true)
	_layout()
	_body.pivot_offset = _body.size / 2.0
	_body.position.x = size.x + 50
	var tw := create_tween()
	tw.tween_property(_body, "position:x", (size.x - _body.size.x) / 2.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_bubble_in)
	Audio.say_after("order." + String(o.id))


func _bubble_in() -> void:
	_layout()
	UI.pop_in(_bubble, 0.3)
	Audio.play("pop")


## İstek balonundaki gölge, öğe keşfedilince renklenir.
func refresh_known() -> void:
	if _want_icon and is_instance_valid(_want_icon):
		_want_icon.silhouette = not SaveManager.is_known(wants())


func line() -> String:
	return Loc.t("order." + String(order.get("id", "")))


func shake() -> void:
	UI.wobble(_body, 0.18)
	Audio.play("wrong")


func leave_happy() -> void:
	order = {}
	_bubble.visible = false
	var tw := create_tween()
	tw.tween_property(_body, "position:y", _body.position.y - 40, 0.15)
	tw.tween_property(_body, "position:y", _body.position.y, 0.15)
	tw.tween_property(_body, "position:y", _body.position.y - 40, 0.15)
	tw.tween_property(_body, "position:y", _body.position.y, 0.15)
	tw.tween_property(_body, "position:x", size.x + 60, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): _set_visible_customer(false))


func _set_visible_customer(v: bool) -> void:
	_body.visible = v
	_bubble.visible = v


func _on_hover(over: bool) -> void:
	_body.pivot_offset = _body.size / 2.0
	var tw := create_tween()
	tw.tween_property(_body, "scale", Vector2(1.1, 1.1) if over else Vector2.ONE, 0.15)


## Teslim noktası (uçan ikon animasyonu için).
func target_global() -> Vector2:
	return _body.get_global_rect().get_center()

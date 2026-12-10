class_name Shelf
extends Control
## Malzeme Rafı: yatay kaydırmalı ikon dizisi.
## Neredeyse yatay hareket = kaydır, yukarı/çapraz hareket = sürükle, kısa dokunuş = kazana at.

signal item_tapped(id: String, global_pos: Vector2)

const SLOT := 112.0
const GAP := 14.0
const DRAG_START := 14.0

var _content: Control
var _slots: Dictionary = {}   # id -> ItemIcon
var _order: Array[String] = []
var _scroll := 0.0
var _velocity := 0.0
var _press_id := ""
var _press_pos := Vector2.ZERO
var _mode := 0                # 0 yok, 1 kaydırma, 2 sürükleme
var _last_move_x := 0.0


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_content = Control.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)
	resized.connect(_layout)


func _draw() -> void:
	# raf tahtası
	var r := Rect2(Vector2.ZERO, size)
	draw_style_box(UI.box(Color("f3c995"), 30, 0), r)
	draw_rect(Rect2(0, size.y - 22, size.x, 22), Color("d9a46d"))
	draw_rect(Rect2(0, size.y - 26, size.x, 4), Color("c08850"))


## Kategori filtresi ("" = hepsi). Raf uzadıkça çocuk aradığını kategoriden bulabilir.
signal filter_changed(category: String)
var filter := ""
var _all: Array[String] = []


func set_items(ids: Array) -> void:
	_all.assign(ids)
	_rebuild()


func _rebuild() -> void:
	for c in _content.get_children():
		c.queue_free()
	_slots.clear()
	_order.clear()
	for id in _all:
		if _matches(id):
			_add_slot(id)
	_layout()


func _matches(id: String) -> bool:
	return filter == "" or GameData.item(id).get("category", "") == filter


func set_filter(cat: String) -> void:
	filter = cat
	_scroll = 0.0
	_velocity = 0.0
	_rebuild()
	filter_changed.emit(cat)


## Raftaki öğelerin kategorileri (kitaptaki sırayla).
func categories() -> Array[String]:
	var out: Array[String] = []
	for c in GameData.CATEGORY_ORDER:
		for id in _all:
			if GameData.item(id).get("category", "") == c:
				out.append(c)
				break
	return out


## Öğe filtre yüzünden gizliyse filtreyi kaldırır.
func ensure_visible(id: String) -> void:
	if _all.has(id) and not _slots.has(id):
		set_filter("")


## at: rafta yerleşeceği sıra (-1: sona). Paket laboratuvarında yeni paket öğesi
## diğer paket öğelerinin yanına girer, 80 Ev öğesinin arkasına değil.
func add_item(id: String, scroll_to: bool = true, at: int = -1) -> void:
	if _all.has(id):
		return
	if at < 0 or at >= _all.size():
		_all.append(id)
	else:
		_all.insert(at, id)
	if not _matches(id):
		set_filter("")
	var ic: ItemIcon = _slots[id] if _slots.has(id) else _add_slot(id)
	# Görünen sıra _all'u izlesin
	var order: Array[String] = []
	for x in _all:
		if _slots.has(x):
			order.append(x)
	_order = order
	_layout()
	if scroll_to:
		scroll_to_item(id)
	ic.pivot_offset = ic.size / 2.0
	ic.scale = Vector2.ZERO
	var tw := ic.create_tween()
	tw.tween_property(ic, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.25)


func _add_slot(id: String) -> ItemIcon:
	var ic := ItemIcon.make(id, SLOT)
	_content.add_child(ic)
	_slots[id] = ic
	_order.append(id)
	return ic


func has_item(id: String) -> bool:
	return _all.has(id)


func slot_global_center(id: String) -> Vector2:
	if not _slots.has(id):
		return get_global_rect().get_center()
	var ic: ItemIcon = _slots[id]
	return ic.get_global_rect().get_center()


func highlight(id: String, on: bool) -> void:
	if on:
		ensure_visible(id)
	if not _slots.has(id):
		return
	var ic: ItemIcon = _slots[id]
	if on:
		ic.ring_color = UI.ACCENT
		ic.set_meta("pulse", UI.pulse(ic, 1.15, 0))
	else:
		ic.ring_color = Color.TRANSPARENT
		if ic.has_meta("pulse"):
			var tw: Tween = ic.get_meta("pulse")
			if tw and tw.is_valid():
				tw.kill()
		ic.scale = Vector2.ONE
	ic.queue_redraw()


func _content_width() -> float:
	return GAP + _order.size() * (SLOT + GAP)


func _max_scroll() -> float:
	return maxf(0.0, _content_width() - size.x)


func _layout() -> void:
	var y := (size.y - 22 - SLOT) / 2.0
	var total := _content_width()
	var offset_x := 0.0
	if total < size.x:
		offset_x = (size.x - total) / 2.0
	for i in _order.size():
		var ic: ItemIcon = _slots[_order[i]]
		ic.position = Vector2(offset_x + GAP + i * (SLOT + GAP), y)
		ic.size = Vector2(SLOT, SLOT)
	_scroll = clampf(_scroll, 0.0, _max_scroll())
	_content.position.x = -_scroll
	queue_redraw()


func scroll_to_item(id: String) -> void:
	var i := _order.find(id)
	if i < 0:
		return
	var target := clampf(GAP + i * (SLOT + GAP) - size.x / 2.0 + SLOT / 2.0, 0.0, _max_scroll())
	var tw := create_tween()
	tw.tween_method(_set_scroll, _scroll, target, 0.4).set_trans(Tween.TRANS_SINE)


func _set_scroll(v: float) -> void:
	_scroll = clampf(v, 0.0, _max_scroll())
	_content.position.x = -_scroll


func _process(delta: float) -> void:
	if _mode == 0 and absf(_velocity) > 5.0:
		_set_scroll(_scroll + _velocity * delta)
		_velocity = lerpf(_velocity, 0.0, clampf(delta * 4.0, 0.0, 1.0))


func _id_at(local_pos: Vector2) -> String:
	for id in _order:
		var ic: ItemIcon = _slots[id]
		var r := Rect2(ic.position + _content.position, ic.size).grow(GAP / 2.0)
		if r.has_point(local_pos):
			return id
	return ""


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
			_set_scroll(_scroll + 60.0)
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT:
			_set_scroll(_scroll - 60.0)
			accept_event()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_press_id = _id_at(mb.position)
			_press_pos = mb.position
			_mode = 0
			_velocity = 0.0
		else:
			if _mode == 0 and _press_id != "":
				item_tapped.emit(_press_id, slot_global_center(_press_id))
			_press_id = ""
			_mode = 0
		accept_event()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		if not (mm.button_mask & MOUSE_BUTTON_MASK_LEFT):
			return
		var d := mm.position - _press_pos
		if _mode == 0 and d.length() > DRAG_START:
			# Raf ekranın altında: yukarı doğru belirgin bir bileşen = sürükle (çapraz dahil),
			# neredeyse yatay hareket = kaydır.
			if _press_id == "" or -d.y < absf(d.x) * 0.25:
				_mode = 1
			else:
				_mode = 2
				_start_drag(_press_id)
		# Kaydırırken parmak rafın üstünden dışarı çıkarsa niyet sürüklemedir (ör. müşteriye doğru).
		if _mode == 1 and _press_id != "" and mm.position.y < -30.0:
			_mode = 2
			_velocity = 0.0
			_start_drag(_press_id)
		if _mode == 1:
			_set_scroll(_scroll - mm.relative.x)
			_velocity = -mm.relative.x / maxf(get_process_delta_time(), 0.001)
			_velocity = clampf(_velocity, -2500.0, 2500.0)
		accept_event()


func _start_drag(id: String) -> void:
	var preview := Control.new()
	var ic := ItemIcon.make(id, SLOT * 1.15)
	ic.position = -ic.size / 2.0
	preview.add_child(ic)
	force_drag({"type": "item", "id": id}, preview)
	Audio.play("pop")
	if _slots.has(id):
		var slot: ItemIcon = _slots[id]
		slot.modulate.a = 0.4
		var tw := slot.create_tween()
		tw.tween_property(slot, "modulate:a", 1.0, 0.3).set_delay(0.3)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_mode = 0
		_press_id = ""

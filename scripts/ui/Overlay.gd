class_name Overlay
extends Control
## Üst katman penceresi tabanı: karartma + ortada panel + kapanma sinyali.

signal closed

var panel: PanelContainer
var body: VBoxContainer
var dim_closes := true
var _closing := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var d := UI.dimmer()
	add_child(d)
	d.gui_input.connect(_on_dim_input)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	panel = PanelContainer.new()
	center.add_child(panel)
	body = VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 14)
	panel.add_child(body)
	build()
	await get_tree().process_frame
	_before_show()
	UI.pop_in(panel, 0.3)


## Alt sınıflar içerik ekler.
func build() -> void:
	pass


## İlk yerleşimden sonra, görünmeden hemen önce (ör. boyut ayarı için).
func _before_show() -> void:
	pass


func _on_dim_input(event: InputEvent) -> void:
	if dim_closes and event is InputEventMouseButton and event.pressed:
		close()


func add_close_button() -> Button:
	var b := UI.icon_button("✖️", 80, 34)
	b.pressed.connect(close)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	body.add_child(b)
	body.move_child(b, 0)
	return b


func close() -> void:
	if _closing:
		return
	_closing = true
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.15)
	await tw.finished
	closed.emit()
	queue_free()

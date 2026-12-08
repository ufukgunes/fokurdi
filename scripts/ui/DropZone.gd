class_name DropZone
extends Control
## Görünmez bırakma alanı. Kazanın çevresinde geniş "mıknatıs alanı" olarak kullanılır.

signal dropped(data: Dictionary, global_pos: Vector2)
signal hover_changed(over: bool)

var accepts: Callable = func(_d): return true
var _hover := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	var ok: bool = data is Dictionary and accepts.call(data)
	if ok and not _hover:
		_hover = true
		hover_changed.emit(true)
	return ok


func _drop_data(at: Vector2, data: Variant) -> void:
	_set_hover(false)
	dropped.emit(data, get_global_transform() * at)


func _set_hover(v: bool) -> void:
	if _hover != v:
		_hover = v
		hover_changed.emit(v)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END or what == NOTIFICATION_MOUSE_EXIT:
		_set_hover(false)

class_name HoldButton
extends Button
## Geri alınamaz işlemler için: belirtilen süre basılı tutulunca `held` sinyali verir.

signal held

var hold_sec := 3.0
var label_text := ""
var _t := 0.0
var _down := false
var _fired := false


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size.y = maxf(custom_minimum_size.y, UI.MIN_TOUCH * 0.8)
	text = label_text
	button_down.connect(_press)
	button_up.connect(_release)


func _press() -> void:
	_down = true
	_fired = false


func _release() -> void:
	_down = false
	_t = 0.0
	text = label_text


func _process(delta: float) -> void:
	if not _down or _fired:
		return
	_t += delta
	text = "%s  %d%%" % [label_text, int(clampf(_t / hold_sec, 0.0, 1.0) * 100.0)]
	if _t >= hold_sec:
		_fired = true
		_down = false
		text = label_text
		held.emit()

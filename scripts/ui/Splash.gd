class_name Splash
extends Control
## Açılış: Fokurdi uyanır, esner, "Hadi karıştıralım!" — tek dokunuşla oyuna giriş.

signal finished

var main: Main
var _fok: Fokurdi
var _done := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = UI.BG_TOP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	var title := UI.label("Fokurdi", 96, UI.COPPER_DARK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(c)
	_fok = Fokurdi.new()
	c.add_child(_fok)
	_fok.hat_icon = GameData.hat(SaveManager.equipped_hat()).get("icon", "")
	var tap := UI.emoji_label("👆", 70)
	v.add_child(tap)
	UI.pulse(tap, 1.2, 0)
	await get_tree().process_frame
	_fok.play(Fokurdi.State.SLEEPY)


func _gui_input(event: InputEvent) -> void:
	if _done:
		return
	if event is InputEventMouseButton and event.pressed:
		_done = true
		_wake()


func _wake() -> void:
	_fok.play(Fokurdi.State.DISCOVER)
	Audio.play("discover")
	Audio.say("ui.lets_mix")
	await get_tree().create_timer(1.1).timeout
	if SaveManager.profiles().size() > 1:
		var picker := ProfilePicker.new()
		picker.main = main
		main.add_overlay(picker)
		await picker.closed
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	await tw.finished
	finished.emit()
	queue_free()

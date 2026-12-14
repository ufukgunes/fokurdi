class_name SleepOverlay
extends Control
## Günlük süre dolunca: Fokurdi uyur. Nazik kapanış; o gün yalnız ebeveyn kilidiyle uzatılır,
## ertesi gün kendiliğinden uyanır.

var main: Main
var _fok: Fokurdi
var _check := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color("1f2147")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 20)
	add_child(v)
	var moon := UI.emoji_label("🌙", 90)
	v.add_child(moon)
	var c := CenterContainer.new()
	v.add_child(c)
	_fok = Fokurdi.new()
	c.add_child(_fok)
	_fok.hat_icon = GameData.hat(SaveManager.equipped_hat()).get("icon", "")
	var lbl := UI.label(Loc.t("ui.sleep"), 38, Color("f2e9c9"))
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(lbl)
	var lock := UI.icon_button("🔒", 72, 30)
	lock.modulate.a = 0.6
	lock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	lock.pressed.connect(func(): main.open_parent_gate(_extend))
	v.add_child(lock)
	await get_tree().process_frame
	_fok.play(Fokurdi.State.SLEEPY)
	Audio.play("snore")
	Audio.say("ui.sleep")


## Yeni gün başladıysa (uygulama gece açık kaldı ya da arka plandan sabah döndü)
## ya da ebeveyn sınırı kaldırdıysa Fokurdi kendiliğinden uyanır.
func _process(delta: float) -> void:
	_check += delta
	if _check < 1.0:
		return
	_check = 0.0
	if not Settings.is_time_up():
		set_process(false)
		# Katmandan hemen çıkar (has_overlay doğru olsun); yeni günse laboratuvar günün hediyesini verir.
		get_parent().remove_child(self)
		if main and main.current and main.current.has_method("check_daily"):
			main.current.call("check_daily")
		queue_free()


func _extend() -> void:
	Settings.extend_today(15)
	queue_free()

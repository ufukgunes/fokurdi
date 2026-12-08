class_name Main
extends Control
## Kök sahne: arka plan, ekran yönlendirici, üst katman pencereleri (keşif, ebeveyn kilidi, uyku...).

var screen_layer: Control
var overlay_layer: Control
var background: Background
var current: Control
var current_name := ""
var _sleep: Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UI.make_theme()
	background = Background.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	screen_layer = Control.new()
	screen_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(screen_layer)
	overlay_layer = Control.new()
	overlay_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay_layer)
	Settings.time_up.connect(_on_time_up)
	Store.purchase_completed.connect(_on_purchase_completed)
	get_tree().set_auto_accept_quit(true)
	if SaveManager.check_daily_login(Settings.today()):
		SaveManager.add_hints(1)
		set_meta("daily_hint", true)
	if not has_meta("skip_splash"):
		_show_splash()
	else:
		goto("lab")


func _show_splash() -> void:
	var s := Splash.new()
	s.main = self
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.add_child(s)
	s.finished.connect(func(): goto("lab"))


# --------------------------------------------------------------- ekranlar

func goto(screen: String, params: Dictionary = {}) -> void:
	if current:
		current.queue_free()
		current = null
	var node: Control
	match screen:
		"lab": node = LabScreen.new()
		"book": node = BookScreen.new()
		"map": node = MapScreen.new()
		"color": node = ColorScreen.new()
		"wardrobe": node = WardrobeScreen.new()
		"parent": node = ParentZoneScreen.new()
		_:
			push_error("Bilinmeyen ekran: " + screen)
			node = LabScreen.new()
	node.set("main", self)
	node.set("params", params)
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	current = node
	current_name = screen
	var lab_pack: String = params.get("pack", "home")
	background.set_theme_name("space" if screen == "lab" and lab_pack == "space" else ("night" if screen == "parent" else ("color" if screen == "color" else "home")))
	match screen:
		"lab": Audio.play_music("lab_" + lab_pack)
		"color": Audio.play_music("color")
		_: pass
	screen_layer.add_child(node)
	node.modulate.a = 0.0
	node.create_tween().tween_property(node, "modulate:a", 1.0, 0.2)
	if Settings.is_time_up():
		_on_time_up()


# --------------------------------------------------------------- katmanlar

func add_overlay(node: Control) -> void:
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.add_child(node)


func has_overlay() -> bool:
	return overlay_layer.get_child_count() > 0


## Keşif kartını gösterir; kapanınca döner.
func show_discovery(id: String) -> void:
	var p := DiscoveryPopup.new()
	p.item_id = id
	add_overlay(p)
	await p.closed


func show_info(id: String) -> void:
	var p := DiscoveryPopup.new()
	p.item_id = id
	p.info_mode = true
	add_overlay(p)
	await p.closed


## Ebeveyn kilidi: başarılıysa on_success çağrılır.
func open_parent_gate(on_success: Callable) -> void:
	var g := ParentGate.new()
	add_overlay(g)
	var ok: bool = await g.done
	if ok:
		on_success.call()


## "Büyüğünü çağır" kartı (kilitli paket).
func show_call_adult(pack: String) -> void:
	var c := CallAdultCard.new()
	c.pack = pack
	c.main = self
	add_overlay(c)
	await c.closed


func _on_time_up() -> void:
	if is_instance_valid(_sleep):
		return
	_sleep = SleepOverlay.new()
	_sleep.main = self
	add_overlay(_sleep)


func _on_purchase_completed(product_id: String) -> void:
	# Pakete ait ücretsiz kostümler açılır.
	for h in GameData.wardrobe:
		if h.pack != "" and Store.is_pack_owned(h.pack):
			SaveManager.give_hat(h.id)
	if current and current.has_method("on_purchase"):
		current.call("on_purchase", product_id)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_back()


func _go_back() -> void:
	if has_overlay():
		var top := overlay_layer.get_child(overlay_layer.get_child_count() - 1)
		if top.has_method("close") and not (top is SleepOverlay):
			top.call("close")
		return
	if current_name != "lab":
		goto("lab")

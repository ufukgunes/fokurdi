class_name Main
extends Control
## Kök sahne: arka plan, ekran yönlendirici, üst katman pencereleri (keşif, ebeveyn kilidi, uyku...).

var screen_layer: Control
var overlay_layer: Control
var background: Background
var current: Control
var current_name := ""
var _sleep: Control
## Son açılan laboratuvar: geri tuşu oraya döner.
var last_lab_pack := "home"
var _locked_hint_shown := {}
var _last_lab_profile := ""
## Ekran katmanına son uygulanan güvenli alan boşlukları (değişmedikçe yeniden uygulanmaz).
var _safe_applied := {}
## Açılışta ve her satın almadan sonra çalışır, işi bitince kendini siler.
var emoji_warmer: EmojiWarmer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UI.make_theme()
	background = Background.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	# İlk kitap/raf açılışında takılma olmasın: emojileri arka planda önbelleğe al.
	warm_emojis()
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
	# Android geri tuşu uygulamayı kapatmasın; _go_back ekranlar arasında geri götürür.
	get_tree().set_quit_on_go_back(false)
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	# Android çentik bilgisini açılıştan sonra verir; telefon ters yatay çevrilince pencere boyutu değişmez ama çentik
	# öbür kenara geçer. İkisinde de boyut sinyali gelmez: güvenli alan yarım saniyede bir yeniden okunur.
	if OS.has_feature("mobile"):
		var safe_timer := Timer.new()
		safe_timer.wait_time = 0.5
		safe_timer.autostart = true
		safe_timer.process_mode = Node.PROCESS_MODE_ALWAYS
		safe_timer.timeout.connect(_apply_safe_area)
		add_child(safe_timer)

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
	if screen == "lab" and not params.has("pack"):
		# Geri düğmeleri: çocuğun en son bulunduğu laboratuvara dön (hâlâ açıksa).
		params = {"pack": last_lab_pack if _last_lab_profile == SaveManager.active_profile() and can_enter_lab(last_lab_pack) else "home"}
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
	var bg := "home"
	match screen:
		"lab":
			bg = lab_pack
			last_lab_pack = lab_pack
			_last_lab_profile = SaveManager.active_profile()
		"parent": bg = "night"
		"color": bg = "color"
		"map": bg = "map"
		"book", "wardrobe": bg = "plain"
	background.set_theme_name(bg)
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


## Laboratuvarda kilitli tarif: tam ekran kart bu oturumda bu paket için ilk kez mi? (Harita kapısı her zaman açar.)
func first_locked_hint(pack: String) -> bool:
	if _locked_hint_shown.has(pack):
		return false
	_locked_hint_shown[pack] = true
	return true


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
	# Yeni laboratuvarın emojileri de önbelleğe alınsın (ilk kitap açılışı takılmasın).
	warm_emojis()
	if current and current.has_method("on_purchase"):
		current.call("on_purchase", product_id)


## Ücretsiz ve sahip olunan laboratuvarların emojilerini arka planda çizer (EmojiWarmer). Isıtıcı hâlâ
## çalışıyorsa yalnız listesi yenilenir; önbellekte olan emojiyi yeniden çizmek ucuzdur.
func warm_emojis() -> void:
	if not is_instance_valid(emoji_warmer) or emoji_warmer.is_queued_for_deletion():
		emoji_warmer = EmojiWarmer.new()
		add_child(emoji_warmer)
	emoji_warmer.start(EmojiWarmer.owned_item_ids())


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_back()


# --------------------------------------------------------------- güvenli alan

## Çentik / kamera deliği / yuvarlak köşe: arka plan tam ekran kalır, düğmeler güvenli alana çekilir.
func _apply_safe_area() -> void:
	if not OS.has_feature("mobile"):
		return
	var ins := safe_insets(DisplayServer.get_display_safe_area(), DisplayServer.window_get_size(), get_viewport_rect().size)
	if ins == _safe_applied:
		return
	_safe_applied = ins
	print("Güvenli alan: ", ins)
	# Pencereler (overlay) ortalı ve karartması tam ekran kalmalı: yalnız ekran katmanı içeri çekilir.
	screen_layer.offset_left = ins.left
	screen_layer.offset_top = ins.top
	screen_layer.offset_right = -ins.right
	screen_layer.offset_bottom = -ins.bottom


## Ekran pikseli cinsinden güvenli alanı sahne (viewport) birimlerine çevirir.
## Kenar başına en çok %8: hatalı değerlerde arayüz ezilmesin.
static func safe_insets(safe: Rect2i, window: Vector2i, viewport: Vector2) -> Dictionary:
	var out := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
	if window.x <= 0 or window.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return out
	var sx := viewport.x / float(window.x)
	var sy := viewport.y / float(window.y)
	out.left = clampf(safe.position.x * sx, 0.0, viewport.x * 0.08)
	out.right = clampf((window.x - safe.end.x) * sx, 0.0, viewport.x * 0.08)
	out.top = clampf(safe.position.y * sy, 0.0, viewport.y * 0.08)
	out.bottom = clampf((window.y - safe.end.y) * sy, 0.0, viewport.y * 0.08)
	return out


static func can_enter_lab(pack: String) -> bool:
	return GameData.lab_packs().has(pack) and (GameData.is_free_pack(pack) or Store.is_pack_owned(pack))


func _go_back() -> void:
	if has_overlay():
		var top := overlay_layer.get_child(overlay_layer.get_child_count() - 1)
		if top.has_method("close") and not (top is SleepOverlay):
			top.call("close")
		return
	if current_name != "lab":
		goto("lab")

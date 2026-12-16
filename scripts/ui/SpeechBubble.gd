class_name SpeechBubble
extends PanelContainer
## Fokurdi / müşteri konuşma balonu. Metin destekleyicidir; asıl iletişim ses + ikon.

var _label: Label
var _icons: HBoxContainer
var _timer: SceneTreeTimer
var tail_left := true
## >= 0 ise balonun sağ kenarı bu x'te durur (genişlik her konuşmada değiştiği için say() içinde uygulanır).
var right_edge := -1.0
## Konuşan karakter (talk(sn) metodu varsa ağzı oynar).
var speaker: Node = null
## Balonun örtmemesi gereken alan (ebeveyn koordinatında; laboratuvarda kategori düğmeleri). Çakışırsa
## balon daralır ve sağa yaslı kalır (yüzü kapatmama kuralı önce gelir). Boş dikdörtgen = yok.
var avoid := Rect2()

const LABEL_W := 260.0
const LABEL_MIN_W := 170.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UI.box(Color.WHITE, 26, 4, Color("e7c9a9")))
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(v)
	_icons = HBoxContainer.new()
	_icons.alignment = BoxContainer.ALIGNMENT_CENTER
	_icons.add_theme_constant_override("separation", 6)
	v.add_child(_icons)
	_label = UI.label("", 30)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.custom_minimum_size.x = LABEL_W
	v.add_child(_label)
	visible = false


## icons: öğe id'leri; "?" -> gölge soru işareti. text boşsa sadece ikon.
func say(text: String, seconds: float = 2.8, icons: Array = [], by_speaker: bool = true) -> void:
	if by_speaker and speaker and is_instance_valid(speaker) and speaker.has_method("talk"):
		speaker.call("talk", minf(seconds, 0.6 + text.length() * 0.05))
	_label.text = text
	_label.visible = text != ""
	for c in _icons.get_children():
		# Hemen çıkar: aşağıdaki reset_size() eski ikonları da ölçüp balonu geniş bırakmasın
		_icons.remove_child(c)
		c.queue_free()
	for id in icons:
		if id == "+":
			_icons.add_child(UI.label("+", 40))
		elif String(id).begins_with("shadow:"):
			_icons.add_child(ItemIcon.make(String(id).substr(7), 76, true))
		else:
			_icons.add_child(ItemIcon.make(id, 76))
	_icons.visible = not icons.is_empty()
	visible = true
	_fit()
	await get_tree().process_frame
	UI.pop_in(self, 0.25)
	if seconds > 0.0:
		var t := get_tree().create_timer(seconds)
		_timer = t
		await t.timeout
		if _timer == t:
			hide_bubble()


## Boyut ve yatay konum: sağ kenar right_edge'de; avoid ile çakışıyorsa metin alanı daralır.
func _fit() -> void:
	_label.custom_minimum_size.x = LABEL_W
	reset_size()
	if right_edge < 0.0:
		return
	position.x = maxf(8.0, right_edge - size.x)
	if avoid.has_area() and Rect2(position, size).intersects(avoid):
		var room := right_edge - (avoid.end.x + 8.0)
		if size.x > room:
			_label.custom_minimum_size.x = maxf(LABEL_MIN_W, LABEL_W - (size.x - room))
			reset_size()
			position.x = maxf(8.0, right_edge - size.x)


func hide_bubble() -> void:
	_timer = null
	if not visible:
		return
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	tw.tween_callback(hide)

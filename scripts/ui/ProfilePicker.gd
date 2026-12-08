class_name ProfilePicker
extends Overlay
## "Kim oynuyor?" — yazısız, büyük hayvan avatarları. Birden fazla çocuk profili varken açılır.

signal picked(id: String)

var main: Main


func build() -> void:
	dim_closes = false
	var title := UI.label(Loc.t("ui.who_plays"), 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	body.add_child(row)
	for p in SaveManager.profiles():
		var b := UI.icon_button(p.avatar, 170, 110)
		if p.id == SaveManager.active_profile():
			b.add_theme_stylebox_override("normal", UI.box(Color("ffe7c7"), 40, 6, UI.GOLD))
		b.pressed.connect(_pick.bind(String(p.id)))
		row.add_child(b)
	Audio.say("ui.who_plays")


func _pick(id: String) -> void:
	if id != SaveManager.active_profile():
		SaveManager.switch_profile(id)
	Audio.play("pop")
	picked.emit(id)
	close()

class_name CallAdultCard
extends Overlay
## "Büyüğünü çağır" kartı: kilitli kapının arkasındaki 6 sürpriz silueti + öğrenme ikonları.
## Çocuğa asla fiyat gösterilmez; fiyatlar ebeveyn kilidinin arkasındadır.

var pack := "space"
var main: Main


func build() -> void:
	add_close_button()
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 16)
	body.add_child(head)
	head.add_child(UI.emoji_label(GameData.packs.get(pack, {}).get("icon", "🚪"), 80))
	var t := UI.label(Loc.t("pack." + pack), 44)
	head.add_child(t)
	var line := UI.label(Loc.t("ui.call_adult"), 30)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(line)
	var grid := HBoxContainer.new()
	grid.alignment = BoxContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("separation", 12)
	body.add_child(grid)
	var shown := 0
	for id in GameData.discoverable_in_pack(pack):
		if GameData.item(id).trial and SaveManager.is_known(id):
			continue
		grid.add_child(ItemIcon.make(id, 92, true))
		shown += 1
		if shown >= 6:
			break
	var learn := UI.label(GameData.packs.get(pack, {}).get("learn_icons", ""), 46)
	learn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(learn)
	var call_btn := UI.text_button("👨‍👩‍👧  ➡️  🔒", 40)
	call_btn.custom_minimum_size = Vector2(320, 96)
	call_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	call_btn.pressed.connect(_call_parent)
	body.add_child(call_btn)
	Audio.say("ui.call_adult")


func _call_parent() -> void:
	var m := main
	var p := pack
	await close()
	m.open_parent_gate(func(): m.goto("parent", {"focus_pack": p}))

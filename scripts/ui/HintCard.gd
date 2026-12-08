class_name HintCard
extends Overlay
## Fokurdi'nin fısıldadığı ipucu: kademe 1 kategori, 2 bir malzeme, 3 ikinci malzemenin silueti.

var item_id := ""
var level := 1


func build() -> void:
	add_close_button()
	panel.custom_minimum_size = Vector2(520, 0)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	var known: Array = GameData.base_items(Store.owned_pack_ids())
	known.append_array(SaveManager.data.discovered)
	var h := HintManager.hint_for(item_id, level, GameData.items, GameData.recipes_by_result, known)
	var lines: Array[String] = []
	var cat_name := Loc.t("cat." + String(h.category))
	lines.append(Loc.f("ui.hint_1", {"cat": cat_name}))
	var cat_chip := UI.text_button(BookScreen.CATEGORY_ICONS.get(h.category, "•") + " " + cat_name, 26)
	cat_chip.add_theme_stylebox_override("normal", UI.box(UI.category_color(h.category), 22, 3, UI.category_color(h.category).darkened(0.15)))
	cat_chip.disabled = true
	if level == 1:
		body.add_child(cat_chip)
	if level >= 2 and h.first != "":
		row.add_child(ItemIcon.make(h.first, 100, not SaveManager.is_known(h.first)))
		row.add_child(UI.label("+", 48))
		lines.append(Loc.f("ui.hint_2", {"item": Loc.item_name(h.first)}))
		if level >= 3 and h.second != "":
			row.add_child(ItemIcon.make(h.second, 100, true))
			lines.append(Loc.t("ui.hint_3"))
		else:
			row.add_child(UI.label("❔", 64))
		row.add_child(UI.label("=", 48))
	row.add_child(ItemIcon.make(item_id, 110, true))
	var text := UI.label(lines[lines.size() - 1], 30)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 460
	body.add_child(text)
	var dots := UI.label("💡".repeat(level) + "⚪".repeat(HintManager.MAX_LEVEL - level), 30)
	dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(dots)

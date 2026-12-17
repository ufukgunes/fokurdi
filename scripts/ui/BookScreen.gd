class_name BookScreen
extends Control
## Tarif Kitabı: laboratuvar başına sayfalar (kategoriler), keşfedilmemişler gölge.
## Gölgeye dokunmak 1 ipucu hakkı harcar ve bir sonraki ipucu kademesini açar.

const CATEGORY_ICONS := {
	"element": "💧", "nature": "🌿", "weather": "⛅", "plants": "🌱",
	"animals": "🐾", "things": "🏠", "food": "🍯", "space": "🪐",
}

var main: Main
var params: Dictionary = {}
var pack := "home"
var category := ""

var _grid: GridContainer
var _counter: Label
var _hints: Label
var _cat_bar: HBoxContainer
var _bubble: SpeechBubble
var _scroll: ScrollContainer
## Hücre stilleri tüm hücrelerde paylaşılır (yüzlerce kopya oluşturulmasın).
static var _cell_styles: Dictionary = {}


func _ready() -> void:
	pack = params.get("pack", "home")
	if not GameData.packs.has(pack) or pack == "color":
		pack = "home"
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18; root.offset_right = -18; root.offset_top = 14; root.offset_bottom = -10
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	root.add_child(top)
	var back := UI.icon_button("⬅️")
	# Geri: çocuğun geldiği laboratuvar (Android geri tuşuyla aynı). Kitabın açık sayfası satın
	# alınmamış bir paket olabilir; oraya girmek kilitli bir laboratuvar açardı.
	back.name = "Back"
	back.pressed.connect(func(): main.goto("lab"))
	top.add_child(back)
	for p in GameData.lab_packs():
		var b := UI.icon_button(GameData.packs[p].icon)
		b.pressed.connect(_set_pack.bind(p))
		if p == pack:
			b.add_theme_stylebox_override("normal", UI.box(Color("ffd7a8"), 22, 4, UI.COPPER))
		top.add_child(b)
	_counter = UI.label("", COUNTER_FONT)
	_counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Laboratuvar çoğalınca paket düğmeleri yer kaplar: başlık sığmazsa küçülür (en son üç noktayla kısalır),
	# satır ekrandan taşmaz ve düğmeler dokunma boyutunda kalır
	_counter.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_counter.resized.connect(_fit_counter)
	top.add_child(_counter)
	_hints = UI.label("", 34)
	top.add_child(_hints)

	_cat_bar = HBoxContainer.new()
	_cat_bar.add_theme_constant_override("separation", 10)
	root.add_child(_cat_bar)

	var page := PanelContainer.new()
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_stylebox_override("panel", UI.box(Color("fffaf0"), 28, 4, Color("e7c9a9")))
	root.add_child(page)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = 8
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	# Ortalı: geniş ekranda (20:9) sütunlar sığınca artan boşluk sağda toplanmasın
	var center := HBoxContainer.new()
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(center)
	center.add_child(_grid)

	_bubble = SpeechBubble.new()
	add_child(_bubble)
	_bubble.position = Vector2(400, 260)
	SaveManager.hints_changed.connect(func(_n): _refresh_header())
	_build_categories()
	_refresh(true)
	resized.connect(_on_resize)
	_on_resize()


func _on_resize() -> void:
	_grid.columns = maxi(4, int((size.x - 80) / 142.0))


func _set_pack(p: String) -> void:
	main.goto("book", {"pack": p})


func _categories() -> Array[String]:
	var out: Array[String] = []
	for c in GameData.CATEGORY_ORDER:
		for id in GameData.items_in_pack(pack):
			if GameData.item(id).category == c:
				out.append(c)
				break
	return out


func _build_categories() -> void:
	var all := UI.text_button("⭐", 30)
	all.pressed.connect(_set_category.bind(""))
	_cat_bar.add_child(all)
	for c in _categories():
		var b := UI.icon_button(CATEGORY_ICONS.get(c, "•"), 80, 40)
		b.tooltip_text = Loc.t("cat." + c)
		b.add_theme_stylebox_override("normal", UI.box(UI.category_color(c), 22, 3, UI.category_color(c).darkened(0.15)))
		b.pressed.connect(_set_category.bind(c))
		_cat_bar.add_child(b)


func _set_category(c: String) -> void:
	category = c
	_refresh(true)
	if c != "":
		_bubble.say(Loc.t("cat." + c), 1.2)


func _refresh_header() -> void:
	var total := GameData.discoverable_in_pack(pack).size()
	_counter.text = "%s  %d / %d" % [Loc.t("pack." + pack), SaveManager.discovered_count(pack), total]
	_hints.text = "💡 %d" % SaveManager.hints()
	_fit_counter()


const COUNTER_FONT := 34
const COUNTER_MIN_FONT := 20


func _fit_counter() -> void:
	if _counter.size.x <= 0.0:
		return  # henüz yerleşmedi; resized gelince sığdırılır
	var font: Font = _counter.get_theme_font("font")
	var fs := COUNTER_FONT
	while fs > COUNTER_MIN_FONT and font.get_string_size(_counter.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > _counter.size.x:
		fs -= 1
	_counter.add_theme_font_size_override("font_size", fs)


## Kademeli: ekrandaki ilk hücreler hemen, gerisi sonraki karelerde küçük gruplarla kurulur
## (ilk açılış zayıf cihazda tek karede ~70 hücre kurmasın). Bilgi kartı dönüşünde kaydırma
## konumu korunsun diye tam kurulum yapılır.
const FIRST_CELLS := 24
const CELLS_PER_FRAME := 12
var _build_gen := 0


func _refresh(incremental: bool = false) -> void:
	_refresh_header()
	_build_gen += 1
	var gen := _build_gen
	for c in _grid.get_children():
		c.queue_free()
	var ids: Array[String] = []
	for id in GameData.items_in_pack(pack):
		if category == "" or GameData.item(id).category == category:
			ids.append(id)
	var first := mini(FIRST_CELLS, ids.size()) if incremental else ids.size()
	for n in first:
		_grid.add_child(_make_cell(ids[n]))
	var i := first
	while i < ids.size():
		await get_tree().process_frame
		if gen != _build_gen or not is_inside_tree():
			return  # bu arada yeniden kuruldu / ekran kapandı
		for k in mini(CELLS_PER_FRAME, ids.size() - i):
			_grid.add_child(_make_cell(ids[i + k]))
		i += CELLS_PER_FRAME


func _make_cell(id: String) -> Control:
	var known := SaveManager.is_known(id)
	var b := Button.new()
	b.custom_minimum_size = Vector2(130, 170)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS   # hücrenin üstünden sürükleyince kitap kaysın (UI.pass_touch_scroll)
	if _cell_styles.is_empty():
		_cell_styles = {"normal": StyleBoxEmpty.new(), "hover": UI.box(Color(1, 0.9, 0.8, 0.5), 20),
			"pressed": UI.box(Color(1, 0.85, 0.7, 0.7), 20)}
	for k in _cell_styles:
		b.add_theme_stylebox_override(k, _cell_styles[k])
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	b.add_child(v)
	var hold := CenterContainer.new()
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(hold)
	var ic := ItemIcon.make(id, 104, not known)
	hold.add_child(ic)
	if SaveManager.is_unseen(id):
		# Henüz açılmamış yeni keşif: parlak nokta
		var dot := UI.emoji_label("🌟", 26)
		dot.position = Vector2(80, -4)
		dot.size = Vector2(32, 32)
		ic.add_child(dot)
		UI.pulse(dot, 1.25, 0)
	var lvl := SaveManager.hint_level(id)
	var txt := Loc.item_name(id) if known else ("💡".repeat(lvl) if lvl > 0 else "?")
	var l := UI.label(txt, 20 if known else 24, UI.INK if known else UI.COPPER_DARK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 126
	UI.fit_label(l, 122, 2, 15)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	b.pressed.connect(_on_cell.bind(id))
	return b


func _on_cell(id: String) -> void:
	Audio.play("tap")
	if SaveManager.is_known(id):
		SaveManager.mark_seen(id)
		await main.show_info(id)
		_refresh()
		return
	var it := GameData.item(id)
	if not RecipeResolver.is_available(it, Store.owned_pack_ids()):
		_bubble.say(Loc.f("ui.trial_shadow", {"pack": Loc.t("pack." + String(it.pack))}), 2.5)
		return
	var level := SaveManager.hint_level(id)
	if level < HintManager.MAX_LEVEL:
		if SaveManager.use_hint():
			level += 1
			SaveManager.set_hint_level(id, level)
			Audio.play("ding")
		elif level == 0:
			_bubble.say(Loc.t("ui.no_hints"), 3.0)
			Audio.say("ui.no_hints")
			return
	var card := HintCard.new()
	card.item_id = id
	card.level = level
	main.add_overlay(card)
	await card.closed
	_refresh()

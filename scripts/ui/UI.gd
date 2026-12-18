class_name UI
extends RefCounted
## Ortak görsel yardımcılar: tema, renkler, butonlar, paneller.

const COPPER := Color("c8743b")
const COPPER_DARK := Color("8e4a22")
const INK := Color("3b2416")
const CREAM := Color("fff3e2")
const BG_TOP := Color("ffe9cf")
const BG_BOTTOM := Color("ffd7b0")
const ACCENT := Color("ff8a5b")
const GOLD := Color("ffc93c")

const CATEGORY_COLORS := {
	"element": Color("ffd6a5"),
	"nature": Color("cdeac0"),
	"weather": Color("bde0fe"),
	"plants": Color("b9fbc0"),
	"animals": Color("ffc8dd"),
	"things": Color("e2d4f0"),
	"food": Color("fde4cf"),
	"space": Color("c3c7f7"),
}

const MIN_TOUCH := 80.0

static var _circle_tex: Texture2D


static func category_color(cat: String) -> Color:
	return CATEGORY_COLORS.get(cat, Color("eeeeee"))


static func make_theme() -> Theme:
	var th := Theme.new()
	th.default_font_size = 28
	var emoji := emoji_font()
	if emoji:
		# Gömülü emoji yazı tipi: eski Android'lerde yeni emojiler (🪺 🫙…) kutu görünmesin,
		# her cihazda aynı çizim. Metin yine varsayılan yazı tipinden gelir.
		var f := FontVariation.new()
		f.base_font = ThemeDB.fallback_font
		f.fallbacks = [emoji]
		th.default_font = f
	th.set_color("font_color", "Label", INK)
	th.set_color("font_color", "Button", INK)
	th.set_color("font_hover_color", "Button", INK)
	th.set_color("font_pressed_color", "Button", INK)
	th.set_color("font_focus_color", "Button", INK)
	th.set_color("font_color", "CheckBox", INK)
	th.set_color("font_hover_color", "CheckBox", INK)
	th.set_color("font_pressed_color", "CheckBox", INK)
	th.set_color("font_hover_pressed_color", "CheckBox", INK)
	th.set_stylebox("normal", "Button", box(Color("fffaf2"), 22, 3, COPPER.lightened(0.35)))
	th.set_stylebox("hover", "Button", box(Color("fff2df"), 22, 3, COPPER.lightened(0.2)))
	th.set_stylebox("pressed", "Button", box(Color("ffe2c2"), 22, 3, COPPER))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_stylebox("disabled", "Button", box(Color(1, 1, 1, 0.4), 22, 2, Color(0, 0, 0, 0.1)))
	th.set_stylebox("panel", "PanelContainer", box(CREAM, 28, 4, COPPER.lightened(0.3)))
	return th


const EMOJI_FONT_PATH := "res://art/fonts/emoji.ttf"
## Noto Color Emoji bir bitmap yazı tipi (CBDT, tek boy: 109 piksel, 136×128 renkli görüntüler).
const EMOJI_STRIKE_PX := 109


## art/fonts/emoji.ttf varsa (ör. Noto Color Emoji, OFL lisanslı) onu döndürür; yoksa null (sistem emojisi).
## Sabit boy (karar #77): Godot bitmap yazı tipinde her punto ve her ekran büyütmesi için ayrı önbellek açar ve her
## birine aynı tam boy görüntüleri koyar (yalnız çizerken küçültür). 2560x1600 ekranda bu 470 MB'a varıyordu. Sabit
## boyda bütün puntolar tek önbelleği paylaşır, görüntü yine çizerken ölçeklenir: görünüm aynı, önbellek ~25 MB
## (bütün laboratuvarlar alınmışsa ~65 MB; ölçüm: tools/MemProbe.tscn).
static func emoji_font() -> Font:
	if not ResourceLoader.exists(EMOJI_FONT_PATH):
		return null
	var f := load(EMOJI_FONT_PATH) as FontFile
	if f and f.fixed_size == 0:
		f.fixed_size = EMOJI_STRIKE_PX
		f.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	return f


static func box(bg: Color, radius: int = 20, border: int = 0, border_color: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = border_color
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	s.anti_aliasing = true
	return s


## Yazısız, büyük ikon butonu (okuma bilmeyen çocuklar için).
static func icon_button(icon: String, size: float = 88.0, font_size: int = 48) -> Button:
	var b := Button.new()
	b.text = icon
	b.custom_minimum_size = Vector2(maxf(size, MIN_TOUCH), maxf(size, MIN_TOUCH))
	b.add_theme_font_size_override("font_size", font_size)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): Audio.play("tap"))
	return b


static func text_button(text: String, font_size: int = 28) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(MIN_TOUCH, MIN_TOUCH * 0.8)
	b.add_theme_font_size_override("font_size", font_size)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): Audio.play("tap"))
	return b


## Kaydırma kabının içeriği parmakla kaydırılabilsin. Godot'da kart (PanelContainer), düğme ve çizim denetimleri
## dokunmayı varsayılan olarak kendinde tutar (MOUSE_FILTER_STOP): olay ScrollContainer'a ulaşmaz, telefonda sayfa
## yalnız ince kaydırma çubuğundan kayıyordu (2026-12-17, emülatörde). PASS ile dokunuş yine denetime gider,
## sürükleme kaydırmaya döner; kaydırma başlayınca Godot düğmenin basışını iptal eder (sürüklemek düğmeyi tetiklemez).
## Kendi sürüklemesi olanlar ve basılı tutulunca iş yapan düğmeler STOP kalır (keeps_touch).
static func pass_touch_scroll(root: Node) -> void:
	for c in root.get_children():
		if keeps_touch(c):
			continue
		if c is Control and c.mouse_filter == Control.MOUSE_FILTER_STOP:
			c.mouse_filter = Control.MOUSE_FILTER_PASS
		pass_touch_scroll(c)


## Dokunmayı kendinde tutması gereken denetim: kendi sürüklemesi var (kaydırıcı, metin kutusu) ya da basılı tutulunca
## iş yapar (sıfırlama, profil silme). Kaydırma bunların üstünden başlamaz; tutmak kaydırmayla bölünmez.
static func keeps_touch(c: Node) -> bool:
	if c is Slider or c is ScrollBar or c is TextEdit or c is LineEdit or c is ScrollContainer or c is HoldButton:
		return true
	return c is BaseButton and not (c as BaseButton).button_down.get_connections().is_empty()


static func label(text: String, font_size: int = 28, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l


## Metin `width` genişliğinde en çok `max_lines` satıra sığana kadar yazı boyutunu küçültür
## (min_size'a kadar). Etiketi de o satır sayısıyla sınırlar.
static func fit_label(l: Label, width: float, max_lines: int = 2, min_size: int = 14) -> void:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.max_lines_visible = max_lines
	var font: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	# Kelime ortadan bölünmesin: en uzun kelime de tek satıra sığana kadar küçült
	while fs > min_size and (text_lines(l.text, font, fs, width) > max_lines \
			or widest_word(l.text, font, fs) > width):
		fs -= 1
	l.add_theme_font_size_override("font_size", fs)


## Eş boyutlu kartlardan oluşan ızgarayı `area` içine sığdırır (paketler, şapkalar çoğaldıkça ekrandan taşmasın):
## min_cols..max_cols arasından en büyük ölçeği veren sütun sayısını seçer; ölçek en çok 1 (bugünkü düzen aynen kalır).
## Izgara bir kapsayıcıda olmamalı (ölçeği kapsayıcılar yok sayar). Döner: uygulanan ölçek.
static func fit_grid(grid: GridContainer, n: int, cell: Vector2, sep: float, area: Vector2, min_cols: int = 4, max_cols: int = 6) -> float:
	var best := 0.0
	for cols in range(min_cols, max_cols + 1):
		var c: int = clampi(n, 1, cols)
		var rows: int = maxi(1, ceili(float(n) / cols))
		var w: float = c * cell.x + (c - 1) * sep
		var h: float = rows * cell.y + (rows - 1) * sep
		var s: float = minf(1.0, minf(area.x / w, area.y / h))
		if s > best + 0.001:
			best = s
			grid.columns = cols
	grid.scale = Vector2(best, best)
	grid.reset_size()
	return best


static func widest_word(text: String, font: Font, font_size: int) -> float:
	var best := 0.0
	for w in text.replace("\n", " ").split(" ", false):
		best = maxf(best, font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	return best


static func text_lines(text: String, font: Font, font_size: int, width: float) -> int:
	var lines := 0
	for para in text.split("\n"):
		var words := para.split(" ", false)
		var cur := ""
		lines += 1
		for w in words:
			# Tek kelime bile sığmıyorsa bölünür: fazladan satır say
			if font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
				lines += 1
			var trial: String = w if cur == "" else cur + " " + w
			if cur != "" and font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
				lines += 1
				cur = w
			else:
				cur = trial
	return lines


## Son çizim: res://art/<tür>/<id>.png içe aktarılmışsa doku, yoksa null (yer tutucu emoji ya da kodla çizim kalır).
## Çizimler parça parça gelebilir; her yer kendi dosyasına bakar. Türler ve ölçüler: docs/ART_GUIDE.md
static func art(kind: String, id: String) -> Texture2D:
	if id == "":
		return null
	var p := "res://art/%s/%s.png" % [kind, id]
	return load(p) if ResourceLoader.exists(p) else null


## Emoji etiketine son çizimi giydirir: çizim varsa metin boşalır ve etiketin alanını dolduran resim görünür,
## yoksa emoji. Etiketin boyutu ve yerleşimi değişmez (kapsayıcıdaki etiket emojili en küçük boyutunu korur).
static func set_art(l: Label, kind: String, id: String, icon: String) -> void:
	var tex := art(kind, id)
	var pic: TextureRect = l.get_node_or_null("Art")
	if tex == null:
		l.text = icon
		if pic:
			pic.visible = false
		return
	if l.text != "":
		l.custom_minimum_size = l.custom_minimum_size.max(l.get_minimum_size())
	l.text = ""
	if pic == null:
		pic = TextureRect.new()
		pic.name = "Art"
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.set_anchors_preset(Control.PRESET_FULL_RECT)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_child(pic)
	pic.texture = tex
	pic.visible = true


static func emoji_label(icon: String, font_size: int) -> Label:
	var l := Label.new()
	l.text = icon
	l.add_theme_font_size_override("font_size", font_size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func circle_texture() -> Texture2D:
	if _circle_tex:
		return _circle_tex
	var sz := 32
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := Vector2(sz / 2.0, sz / 2.0)
	for y in sz:
		for x in sz:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			var a := clampf(sz / 2.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	_circle_tex = ImageTexture.create_from_image(img)
	return _circle_tex


## Tam ekran, yarı saydam karartma.
static func dimmer(alpha: float = 0.45) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(0.15, 0.08, 0.04, alpha)
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_STOP
	return d


static func pop_in(node: CanvasItem, duration: float = 0.35) -> Tween:
	if node is Control:
		var c: Control = node
		c.pivot_offset = c.size / 2.0
	node.scale = Vector2(0.4, 0.4)
	node.modulate.a = 0.0
	var tw := node.create_tween().set_parallel(true)
	tw.tween_property(node, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "modulate:a", 1.0, duration * 0.6)
	return tw


static func wobble(node: Control, amount: float = 0.12) -> void:
	node.pivot_offset = node.size / 2.0
	var tw := node.create_tween()
	tw.tween_property(node, "rotation", amount, 0.06)
	tw.tween_property(node, "rotation", -amount, 0.12)
	tw.tween_property(node, "rotation", amount * 0.5, 0.1)
	tw.tween_property(node, "rotation", 0.0, 0.08)


static func pulse(node: Control, scale_to: float = 1.12, loops: int = 0) -> Tween:
	node.pivot_offset = node.size / 2.0
	var tw := node.create_tween().set_loops(loops)
	tw.tween_property(node, "scale", Vector2(scale_to, scale_to), 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(node, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE)
	return tw

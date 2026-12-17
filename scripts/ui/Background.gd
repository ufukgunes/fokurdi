class_name Background
extends Control
## Laboratuvar arka planı (placeholder): sıcak pastel duvar, raflar, pencere; uzay temasında yıldızlar, okyanusta yosun ve kabarcıklar,
## Tatlı Mutfağı'nda fırın, buhar ve parti flaması; Kış'ta yağan kar, karlı tepeler ve çam.
## Sihirli Orman'da ağaçlar, benekli mantarlar ve ateş böcekleri.
## Son çizim art/backgrounds/<tema>.png varsa kodla çizim yerine o, ekranı dolduracak biçimde (kenarlar kırpılarak) çizilir.

var theme_name := "home"
var _art: Texture2D
var _stars: Array[Vector3] = []
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 90:
		_stars.append(Vector3(rng.randf(), rng.randf() * 0.8, rng.randf_range(1.0, 3.2)))
	resized.connect(queue_redraw)


static func is_dark(n: String) -> bool:
	return n == "space"


func set_theme_name(n: String) -> void:
	theme_name = n
	_art = UI.art("backgrounds", n)
	queue_redraw()


## Çizimi ekranı tam dolduracak kadar büyütür (en-boy oranı korunur), taşan kenarlar eşit kırpılır.
static func cover_rect(tex_size: Vector2, area: Vector2) -> Rect2:
	var s := maxf(area.x / tex_size.x, area.y / tex_size.y)
	var d := tex_size * s
	return Rect2((area - d) / 2.0, d)


func _process(delta: float) -> void:
	if _art == null and theme_name in ["space", "ocean", "bakery", "winter", "forest"]:
		_t += delta
		queue_redraw()


func _draw() -> void:
	if _art:
		draw_texture_rect(_art, cover_rect(_art.get_size(), size), false)
		return
	var w := size.x
	var h := size.y
	match theme_name:
		"space":
			_gradient(Color("1c1f4a"), Color("3b2d6b"))
			for s in _stars:
				var tw := 0.6 + 0.4 * sin(_t * 2.0 + s.x * 30.0)
				draw_circle(Vector2(s.x * w, s.y * h), s.z, Color(1, 1, 0.9, tw))
			draw_circle(Vector2(w * 0.12, h * 0.2), 46, Color("f2e9c9"))
			draw_circle(Vector2(w * 0.12 + 14, h * 0.2 - 8), 12, Color("dcd2ae"))
			draw_circle(Vector2(w * 0.36, h * 0.13), 34, Color("e98a5c"))
			draw_arc(Vector2(w * 0.36, h * 0.13), 52, 0.3, PI - 0.3, 24, Color("f6c79a"), 6.0, true)
			draw_rect(Rect2(0, h * 0.78, w, h * 0.22), Color("2a2550"))
		"dino":
			_gradient(Color("dff3d4"), Color("b9dca0"))
			# uzakta volkan, dumanı ve palmiye siluetleri
			var vx := w * 0.2
			draw_colored_polygon(PackedVector2Array([Vector2(vx - 170, h * 0.74), Vector2(vx - 40, h * 0.3), Vector2(vx + 40, h * 0.3), Vector2(vx + 170, h * 0.74)]), Color("9b8a7a"))
			draw_colored_polygon(PackedVector2Array([Vector2(vx - 40, h * 0.3), Vector2(vx + 40, h * 0.3), Vector2(vx + 22, h * 0.36), Vector2(vx - 22, h * 0.36)]), Color("ff8a4c"))
			for i in 3:
				draw_circle(Vector2(vx + 10 + i * 18, h * (0.24 - i * 0.06)), 18 + i * 8, Color(0.55, 0.52, 0.5, 0.35))
			for k in 4:
				var px := w * (0.42 + k * 0.17)
				draw_line(Vector2(px, h * 0.74), Vector2(px + 10, h * 0.42), Color("7a5a3a"), 10.0)
				for a in 5:
					var ang := -PI * 0.9 + a * PI * 0.2
					draw_line(Vector2(px + 10, h * 0.42), Vector2(px + 10, h * 0.42) + Vector2(cos(ang), sin(ang) * 0.6) * 60.0, Color("5f9e4f"), 9.0)
			draw_rect(Rect2(0, h * 0.74, w, h * 0.26), Color("c9b48a"))
		"ocean":
			_gradient(Color("d4f1fb"), Color("6fbfdc"))
			# yukarıdan süzülen ışık huzmeleri
			for k in 4:
				var x0 := w * (0.14 + k * 0.24)
				draw_colored_polygon(PackedVector2Array([Vector2(x0 - 30, 0), Vector2(x0 + 40, 0), Vector2(x0 + 150, h * 0.74), Vector2(x0 + 30, h * 0.74)]), Color(1, 1, 1, 0.13))
			# iki kenarda sallanan dev yosunlar (ortada Fokurdi ve müşteri kapısı serbest kalır)
			for base_x in [w * 0.03, w * 0.08, w * 0.16, w * 0.9, w * 0.96]:
				var pts := PackedVector2Array()
				for j in 9:
					var y := h * 0.74 - j * h * 0.075
					pts.append(Vector2(base_x + sin(_t * 1.2 + j * 0.7 + base_x) * (6 + j * 2.0), y))
				draw_polyline(pts, Color("3f9a6b"), 12.0, true)
				for j in range(2, 9, 2):
					draw_circle(pts[j] + Vector2(9, 0), 9, Color("58b37f"))
			# yükselen kabarcıklar
			for i in 24:
				var s := _stars[i]
				var y := h * 0.74 - fmod(s.y * h + _t * (18.0 + s.z * 10.0), h * 0.74)
				var x := s.x * w + sin(_t * 2.0 + s.x * 20.0) * 6.0
				draw_arc(Vector2(x, y), 3.0 + s.z * 2.0, 0, TAU, 16, Color(1, 1, 1, 0.55), 2.0, true)
			# kumlu dip ve mercanlar
			draw_rect(Rect2(0, h * 0.74, w, h * 0.26), Color("f0dcae"))
			for c in [Vector3(0.24, 0.74, 26), Vector3(0.28, 0.74, 18), Vector3(0.72, 0.74, 24), Vector3(0.76, 0.74, 16)]:
				draw_circle(Vector2(c.x * w, c.y * h), c.z, Color("f59a8b"))
		"bakery":
			_gradient(Color("fff4ea"), Color("ffdbe3"))
			# fayans şeridi: tezgâhın üstünde pastel kareler
			var tile := 36.0
			var ty := h * 0.52
			for row in int((h * 0.74 - ty) / tile) + 1:
				for col in int(w / tile) + 1:
					if (row + col) % 2 == 0:
						draw_rect(Rect2(col * tile, ty + row * tile, tile - 2, tile - 2), Color(1, 1, 1, 0.5))
			# üstte parti flaması (sol ve sağ düğme gruplarının arasında)
			var fx0 := w * 0.27
			var fx1 := w * 0.64
			draw_line(Vector2(fx0, h * 0.045), Vector2(fx1, h * 0.045), Color("c98c5a"), 3.0)
			var nf := 9
			for k in nf:
				var x := fx0 + (fx1 - fx0) * (k + 0.1) / nf
				var tri := PackedVector2Array([Vector2(x, h * 0.045), Vector2(x + 34, h * 0.045), Vector2(x + 17, h * 0.045 + 40)])
				draw_colored_polygon(tri, Color.from_hsv(fmod(0.95 + k * 0.13, 1.0), 0.35, 1.0))
			# Fokurdi ile müşteri kapısı arasında, rafın altında fırın: kapak camında turuncu ışık, üstünden süzülen buhar
			# (solda kategori düğmeleri ve tanıtım balonu örterdi)
			var ov := Rect2(w * 0.595, h * 0.47, w * 0.15, h * 0.27)
			draw_style_box(UI.box(Color("fbf6f1"), 20, 6, Color("d9c2b2")), ov)
			for k in 3:
				draw_circle(ov.position + Vector2(ov.size.x * (0.25 + k * 0.25), ov.size.y * 0.13), 8, Color("d9c2b2"))
			var glass := Rect2(ov.position + Vector2(ov.size.x * 0.12, ov.size.y * 0.3), Vector2(ov.size.x * 0.76, ov.size.y * 0.55))
			draw_style_box(UI.box(Color("ffc27a"), 14, 4, Color("c98c5a")), glass)
			draw_rect(Rect2(glass.position + Vector2(8, glass.size.y * 0.62), Vector2(glass.size.x - 16, 5)), Color("e89b52"))
			for i in 3:
				var p := fmod(_t * 0.22 + i / 3.0, 1.0)
				var c := Vector2(ov.position.x + ov.size.x * (0.3 + i * 0.2) + sin(_t * 1.4 + i * 2.0) * 7.0, ov.position.y - 6 - p * h * 0.09)
				draw_circle(c, 8 + p * 12, Color(1, 1, 1, 0.6 * (1.0 - p)))
			# fırının üstündeki rafta kek standı ve kavanozlar
			var sy := h * 0.34
			draw_rect(Rect2(w * 0.6, sy, w * 0.13, 10), Color("c98c5a"))
			var st := Vector2(w * 0.625, sy)
			draw_rect(Rect2(st + Vector2(-4, -12), Vector2(8, 12)), Color("e7d3c4"))
			draw_rect(Rect2(st + Vector2(-34, -16), Vector2(68, 6)), Color("e7d3c4"))
			draw_circle(st + Vector2(0, -34), 22, Color("f7a8b8"))
			draw_circle(st + Vector2(0, -58), 7, Color("e0475e"))
			for k in 2:
				var jx := w * (0.67 + k * 0.035)
				var jc := Color("ffe08a") if k == 0 else Color("b9e3ff")
				draw_rect(Rect2(jx, sy - 40, 28, 40), jc)
				draw_rect(Rect2(jx - 2, sy - 48, 32, 9), Color("e89b52"))
			# tezgâh
			draw_rect(Rect2(0, h * 0.74, w, h * 0.26), Color("f3c9ae"))
			draw_rect(Rect2(0, h * 0.74, w, 12), Color("e7ab8c"))
		"winter":
			_gradient(Color("a9cdea"), Color("e3f0fa"))
			# uzakta soluk karlı tepeler (Fokurdi'nin ve kapının arkası sakin kalsın)
			var ground := h * 0.74
			for m in [Vector3(0.1, 0.5, 0.34), Vector3(0.44, 0.55, 0.3), Vector3(0.88, 0.47, 0.36)]:
				var peak := Vector2(m.x * w, m.y * h)
				var l := Vector2(peak.x - m.z * w * 0.5, ground)
				var r := Vector2(peak.x + m.z * w * 0.5, ground)
				draw_colored_polygon(PackedVector2Array([l, peak, r]), Color("c9dcee"))
				draw_colored_polygon(PackedVector2Array([peak, peak.lerp(l, 0.3), peak.lerp(r, 0.3)]), Color("f7fbff"))
			# Fokurdi ile müşteri kapısı arasında karlı çam
			var tx := w * 0.67
			draw_rect(Rect2(tx - 9, ground - 40, 18, 40), Color("8a5a3c"))
			for k in 3:
				var top := ground - 60 - (k + 1) * h * 0.075
				var half := w * (0.075 - k * 0.016)
				var bot := top + h * 0.13
				draw_colored_polygon(PackedVector2Array([Vector2(tx - half, bot), Vector2(tx, top), Vector2(tx + half, bot)]), Color("3f7f6e"))
				draw_colored_polygon(PackedVector2Array([Vector2(tx - half * 0.35, top + h * 0.045), Vector2(tx, top), Vector2(tx + half * 0.35, top + h * 0.045)]), Color("f7fbff"))
			# yağan kar
			for i in 46:
				var s := _stars[i]
				var y := fmod(s.y * h + _t * (22.0 + s.z * 12.0), ground)
				var x := s.x * w + sin(_t * 0.9 + s.x * 30.0) * 10.0
				draw_circle(Vector2(x, y), 2.0 + s.z * 1.3, Color(1, 1, 1, 0.92))
			# karlı zemin
			draw_rect(Rect2(0, ground, w, h - ground), Color("f4f9ff"))
			draw_rect(Rect2(0, ground, w, 12), Color("d6e6f4"))
		"forest":
			_gradient(Color("c9d3f2"), Color("dff0d8"))
			var ground := h * 0.74
			var k := h / 720.0
			# uzakta soluk ağaçlar (Fokurdi'nin ve kapının önü sakin kalsın)
			for tr in [Vector3(0.05, 0.36, 1.0), Vector3(0.2, 0.42, 0.8), Vector3(0.93, 0.34, 1.1)]:
				var cx: float = tr.x * w
				var top: float = tr.y * h
				var r: float = h * 0.1 * tr.z
				draw_rect(Rect2(cx - r * 0.16, top, r * 0.32, ground - top), Color("b59c84"))
				for c in [Vector2(-0.55, 0.25), Vector2(0.55, 0.25), Vector2(0, -0.2)]:
					draw_circle(Vector2(cx + c.x * r, top + c.y * r), r * 0.85, Color("a9d0a4"))
			# Fokurdi ile kapı arasında benekli mantarlar
			for m in [Vector2(0.665, 1.0), Vector2(0.715, 0.55)]:
				var mx: float = m.x * w
				var s: float = m.y * k
				draw_rect(Rect2(mx - 16 * s, ground - 70 * s, 32 * s, 70 * s), Color("f6ecdc"))
				var cap := PackedVector2Array()
				for a in 17:
					var ang := PI + a * PI / 16.0
					cap.append(Vector2(mx + cos(ang) * 62 * s, ground - 66 * s + sin(ang) * 52 * s))
				draw_colored_polygon(cap, Color("e2574c"))
				for d in [Vector3(-30, -86, 9), Vector3(6, -104, 11), Vector3(34, -80, 8), Vector3(-6, -76, 6)]:
					draw_circle(Vector2(mx + d.x * s, ground + d.y * s), d.z * s, Color("fff6ea"))
			# ateş böcekleri: yavaşça süzülür, yanıp söner
			for i in 32:
				var st := _stars[i]
				var p := Vector2(st.x * w + sin(_t * 0.5 + st.x * 20.0) * 22.0 * k, st.y * ground * 0.95 + cos(_t * 0.4 + st.y * 13.0) * 16.0 * k)
				var glow := 0.35 + 0.65 * (0.5 + 0.5 * sin(_t * 2.2 + st.x * 40.0))
				draw_circle(p, 7.0 * k, Color(1.0, 0.95, 0.55, 0.22 * glow))
				draw_circle(p, 2.4 * k, Color(1.0, 0.96, 0.62, glow))
			# yosunlu zemin
			draw_rect(Rect2(0, ground, w, h - ground), Color("a7d391"))
			draw_rect(Rect2(0, ground, w, 12 * k), Color("8cc27a"))
		"night":
			_gradient(Color("f4efe9"), Color("e8e0d6"))
		"map":
			# gökyüzü, bulutlar ve tepeler: oda dekoru (raf/pencere) kartların arasından görünmesin
			_gradient(Color("d6eeff"), Color("fff1dc"))
			for c in [Vector2(0.25, 0.14), Vector2(0.68, 0.08), Vector2(0.9, 0.21)]:
				var p := Vector2(c.x * w, c.y * h)
				for k in 3:
					draw_circle(p + Vector2((k - 1) * 46, -14 if k == 1 else 0), 40 if k == 1 else 30, Color(1, 1, 1, 0.85))
			draw_circle(Vector2(w * 0.18, h * 1.25), h * 0.55, Color("bfe3a8"))
			draw_circle(Vector2(w * 0.85, h * 1.3), h * 0.6, Color("a9d892"))
			draw_circle(Vector2(w * 0.5, h * 1.45), h * 0.62, Color("b6dd9c"))
		"plain":
			_gradient(UI.BG_TOP, UI.BG_BOTTOM)
			draw_rect(Rect2(0, h * 0.74, w, h * 0.26), Color("e9b98a"))
		"color":
			_gradient(Color("fff6e5"), Color("ffe3ef"))
			for i in 7:
				var c := Color.from_hsv(i / 7.0, 0.35, 1.0, 0.35)
				draw_circle(Vector2(w * (0.08 + i * 0.14), h * 0.1 + (i % 2) * 30), 26 + (i % 3) * 8, c)
			draw_rect(Rect2(0, h * 0.8, w, h * 0.2), Color("f6d7b8"))
		_:
			_gradient(UI.BG_TOP, UI.BG_BOTTOM)
			# pencere
			var win := Rect2(w * 0.05, h * 0.16, 180, 150)
			draw_style_box(UI.box(Color("bfe6ff"), 18, 10, Color("c98c5a")), win)
			draw_circle(win.position + Vector2(130, 45), 24, Color("ffe066"))
			draw_line(win.position + Vector2(90, 10), win.position + Vector2(90, 140), Color("c98c5a"), 6.0)
			# raflar ve şişeler
			for row in 2:
				var y := h * (0.22 + row * 0.2)
				draw_rect(Rect2(w * 0.22, y, w * 0.18, 10), Color("c98c5a"))
				for k in 3:
					var cx := w * 0.24 + k * w * 0.055
					var col := Color.from_hsv(fmod(0.12 + row * 0.33 + k * 0.21, 1.0), 0.45, 0.95, 0.9)
					draw_rect(Rect2(cx, y - 38, 26, 38), col)
					draw_rect(Rect2(cx + 7, y - 50, 12, 12), col.darkened(0.2))
			# zemin
			draw_rect(Rect2(0, h * 0.74, w, h * 0.26), Color("e9b98a"))
			for i in int(w / 120.0) + 1:
				draw_line(Vector2(i * 120.0, h * 0.74), Vector2(i * 120.0 - 60, h), Color("dca679"), 3.0)


func _gradient(top: Color, bottom: Color) -> void:
	var steps := 24
	for i in steps:
		var y0 := size.y * i / steps
		var c := top.lerp(bottom, float(i) / steps)
		draw_rect(Rect2(0, y0, size.x, size.y / steps + 1), c)

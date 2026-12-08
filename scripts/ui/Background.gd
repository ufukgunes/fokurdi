class_name Background
extends Control
## Laboratuvar arka planı (placeholder): sıcak pastel duvar, raflar, pencere; uzay temasında yıldızlar.

var theme_name := "home"
var _stars: Array[Vector3] = []
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 90:
		_stars.append(Vector3(rng.randf(), rng.randf() * 0.8, rng.randf_range(1.0, 3.2)))
	resized.connect(queue_redraw)


func set_theme_name(n: String) -> void:
	theme_name = n
	queue_redraw()


func _process(delta: float) -> void:
	if theme_name == "space":
		_t += delta
		queue_redraw()


func _draw() -> void:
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
		"night":
			_gradient(Color("f4efe9"), Color("e8e0d6"))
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

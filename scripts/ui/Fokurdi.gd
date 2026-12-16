class_name Fokurdi
extends Control
## Maskot: konuşan, hapşıran, fokur fokur kaynayan bakır kazan.
## Placeholder çizim tamamen kodla yapılır; son sanat gelince iskelet animasyonuyla değiştirilecek.
## Durumlar: idle, hungry, mixing, discover, sneeze, known, sleepy, happy

enum State { IDLE, HUNGRY, MIXING, DISCOVER, SNEEZE, KNOWN, SLEEPY, HAPPY }

signal state_finished(state: State)

const BODY := Color("c8743b")
const BODY_DARK := Color("a65a2a")
const HIGHLIGHT := Color("e9a46a")
const RIM := Color("6e3a1c")
const EYE_INK := Color("2b1a10")
const CHEEK := Color(1.0, 0.56, 0.64, 0.55)
const DEFAULT_LIQUID := Color("7fd1ae")

var state: State = State.IDLE
var liquid_color := DEFAULT_LIQUID
var mouth_open := 0.0        # 0..1 (malzeme yaklaşınca ağzını açar)
var look := Vector2.ZERO     # göz bebeği yönü (-1..1)
## Giyilen şapka (wardrobe.csv id'si, "" = şapkasız): art/hats/<id>.png varsa o, yoksa emoji.
var hat_id := "":
	set(v):
		hat_id = v
		if _hat:
			UI.set_art(_hat, "hats", v, GameData.hat(v).get("icon", ""))
var floating_item := ""      # kazanda yüzen ilk malzeme (çizim Lab'da)
var body_scale := 1.0

var _t := 0.0
var _blink := 0.0
var _blink_timer := 2.5
var _wink := false
var _squint := 0.0
var _hat: Label
var _zzz: Label
var _bubbles: CPUParticles2D
var _burst: CPUParticles2D
var _smoke: CPUParticles2D
var _stars: CPUParticles2D
var _anim: Tween
var _talk := 0.0


## Konuşma: ağız kısa süre açılıp kapanır (seslendirme/konuşma balonu ile birlikte).
func talk(seconds: float) -> void:
	_talk = maxf(_talk, seconds)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(380, 360)
	size = custom_minimum_size
	pivot_offset = Vector2(size.x / 2.0, size.y - 30)
	_hat = UI.emoji_label("", 96)
	_hat.size = Vector2(160, 120)
	_hat.position = Vector2(size.x / 2.0 - 80 + 78, -62)
	_hat.rotation = 0.25
	add_child(_hat)
	UI.set_art(_hat, "hats", hat_id, GameData.hat(hat_id).get("icon", ""))
	_zzz = UI.label("Z z z", 44, Color("5b6bb5"))
	_zzz.position = Vector2(size.x - 70, 10)
	_zzz.visible = false
	add_child(_zzz)
	_bubbles = _make_particles(12, false)
	_bubbles.position = _center() + Vector2(0, -100)
	_bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_bubbles.emission_rect_extents = Vector2(100, 6)
	_bubbles.direction = Vector2(0, -1)
	_bubbles.spread = 15
	_bubbles.gravity = Vector2(0, -30)
	_bubbles.initial_velocity_min = 20
	_bubbles.initial_velocity_max = 60
	_bubbles.lifetime = 1.3
	_bubbles.scale_amount_min = 0.25
	_bubbles.scale_amount_max = 0.7
	_bubbles.emitting = true
	_burst = _make_particles(70, true)
	_burst.position = _center() + Vector2(0, -110)
	_burst.direction = Vector2(0, -1)
	_burst.spread = 75
	_burst.gravity = Vector2(0, 700)
	_burst.initial_velocity_min = 350
	_burst.initial_velocity_max = 650
	_burst.lifetime = 1.4
	_burst.scale_amount_min = 0.4
	_burst.scale_amount_max = 1.0
	var g := Gradient.new()
	g.colors = PackedColorArray([Color("ff5d8f"), Color("ffc93c"), Color("5ad1ff"), Color("8bd450"), Color("b48cff")])
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	_burst.color_initial_ramp = g
	_smoke = _make_particles(18, true)
	_smoke.position = _center() + Vector2(0, -110)
	_smoke.direction = Vector2(0, -1)
	_smoke.spread = 50
	_smoke.gravity = Vector2(0, -40)
	_smoke.initial_velocity_min = 80
	_smoke.initial_velocity_max = 200
	_smoke.lifetime = 1.4
	_smoke.scale_amount_min = 1.4
	_smoke.scale_amount_max = 2.6
	_smoke.color = Color(0.55, 0.55, 0.58, 0.75)
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	_smoke.color_ramp = fade
	_stars = _make_particles(24, true)
	_stars.position = _center() + Vector2(0, -60)
	_stars.spread = 180
	_stars.gravity = Vector2(0, 200)
	_stars.initial_velocity_min = 200
	_stars.initial_velocity_max = 380
	_stars.lifetime = 1.0
	_stars.color = UI.GOLD
	_stars.scale_amount_min = 0.3
	_stars.scale_amount_max = 0.6
	_update_bubble_color()


func _make_particles(amount: int, one_shot: bool) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = amount
	p.one_shot = one_shot
	p.explosiveness = 1.0 if one_shot else 0.0
	p.emitting = false
	p.texture = UI.circle_texture()
	p.local_coords = true
	add_child(p)
	return p


func _center() -> Vector2:
	return Vector2(size.x / 2.0, size.y / 2.0 + 30)


## Sol gözün dış kenarı (ebeveyn koordinatında x): konuşma balonu bunun soluna yaslanır, yüzü kapatmaz.
func face_left_x() -> float:
	return position.x + _center().x - 56.0 - 34.0 - 8.0


## Kazanın ağzının (malzemelerin düştüğü yer) global konumu.
func mouth_global() -> Vector2:
	return get_global_transform() * (_center() + Vector2(0, -95))


func _process(delta: float) -> void:
	_t += delta
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = randf_range(2.0, 4.5)
		var tw := create_tween()
		tw.tween_property(self, "_blink", 1.0, 0.07)
		tw.tween_property(self, "_blink", 0.0, 0.09)
	# Göz bebekleri: sürüklenen şeyi ya da parmağı takip et.
	var target := Vector2.ZERO
	var vp := get_viewport()
	if vp and vp.gui_is_dragging():
		var m := get_local_mouse_position() - (_center() + Vector2(0, -10))
		target = m.normalized() * clampf(m.length() / 200.0, 0.0, 1.0)
	look = look.lerp(target, clampf(delta * 8.0, 0.0, 1.0))
	_talk = maxf(0.0, _talk - delta)
	queue_redraw()


func set_liquid(c: Color) -> void:
	var tw := create_tween()
	tw.tween_method(_set_liquid_now, liquid_color, c, 0.4)


func _set_liquid_now(v: Color) -> void:
	liquid_color = v
	_update_bubble_color()


func _update_bubble_color() -> void:
	if _bubbles:
		_bubbles.color = liquid_color.lightened(0.35)


# --------------------------------------------------------------- durumlar

func play(s: State) -> void:
	if _anim and _anim.is_valid():
		_anim.kill()
		# Yarıda kesilen animasyonu bekleyen akışlar takılmasın.
		if state != State.SLEEPY:
			state_finished.emit(state)
	rotation = 0.0
	scale = Vector2.ONE
	position.y = _base_y if _base_y_set else position.y
	_capture_base()
	state = s
	_zzz.visible = s == State.SLEEPY
	_bubbles.emitting = s != State.SLEEPY
	_squint = 0.0
	_wink = false
	_anim = create_tween()
	match s:
		State.IDLE:
			mouth_open = 0.0
			_anim.tween_interval(0.01)
		State.HUNGRY:
			_anim.tween_property(self, "mouth_open", 1.0, 0.25)
			_anim.tween_property(self, "rotation", -0.06, 0.3).set_trans(Tween.TRANS_SINE)
			_anim.tween_property(self, "rotation", 0.06, 0.4).set_trans(Tween.TRANS_SINE)
			_anim.tween_property(self, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_SINE)
			_anim.tween_property(self, "mouth_open", 0.0, 0.4).set_delay(0.6)
		State.MIXING:
			Audio.play("mix")
			_anim.tween_property(self, "mouth_open", 0.4, 0.1)
			for i in 3:
				_anim.tween_property(self, "rotation", 0.09, 0.1)
				_anim.tween_property(self, "rotation", -0.09, 0.1)
			_anim.tween_property(self, "rotation", 0.0, 0.08)
			_anim.tween_property(self, "mouth_open", 0.0, 0.1)
		State.DISCOVER:
			_anim.tween_property(self, "scale", Vector2(1.15, 0.82), 0.12)
			_anim.tween_callback(_fx_burst)
			_anim.tween_property(self, "scale", Vector2(0.92, 1.12), 0.1)
			_anim.parallel().tween_property(self, "position:y", _base_y - 70, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_anim.tween_property(self, "position:y", _base_y, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_anim.parallel().tween_property(self, "scale", Vector2(1.12, 0.88), 0.25)
			_anim.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		State.SNEEZE:
			_anim.tween_property(self, "scale", Vector2(0.96, 1.08), 0.25)
			_anim.parallel().tween_property(self, "rotation", -0.12, 0.25)
			_anim.parallel().tween_property(self, "_squint", 1.0, 0.25)
			_anim.tween_callback(_fx_sneeze)
			_anim.tween_property(self, "rotation", 0.16, 0.08)
			_anim.parallel().tween_property(self, "scale", Vector2(1.1, 0.9), 0.08)
			_anim.tween_property(self, "rotation", 0.0, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			_anim.parallel().tween_property(self, "scale", Vector2.ONE, 0.35)
			_anim.tween_property(self, "_squint", 0.0, 0.3).set_delay(0.3)
		State.KNOWN:
			_wink = true
			_anim.tween_property(self, "position:y", _base_y - 22, 0.12)
			_anim.tween_property(self, "position:y", _base_y, 0.14)
			_anim.tween_interval(0.4)
			_anim.tween_callback(_end_wink)
		State.HAPPY:
			_anim.tween_callback(_stars.restart)
			for i in 2:
				_anim.tween_property(self, "position:y", _base_y - 30, 0.14)
				_anim.tween_property(self, "position:y", _base_y, 0.14)
		State.SLEEPY:
			_anim.set_loops()
			_anim.tween_property(self, "scale", Vector2(1.03, 0.97), 1.2).set_trans(Tween.TRANS_SINE)
			_anim.tween_property(self, "scale", Vector2.ONE, 1.2).set_trans(Tween.TRANS_SINE)
	if s != State.SLEEPY:
		_anim.tween_callback(_finish.bind(s))


var _base_y := 0.0
var _base_y_set := false


func _fx_burst() -> void:
	_burst.restart()
	_stars.restart()


func _fx_sneeze() -> void:
	_smoke.restart()
	Audio.play("sneeze")


func _end_wink() -> void:
	_wink = false


func _finish(s: State) -> void:
	if state == s:
		state = State.IDLE
	state_finished.emit(s)


func _capture_base() -> void:
	if not _base_y_set:
		_base_y = position.y
		_base_y_set = true


## Yerleşim değişince temel yüksekliği güncelle.
func reset_base() -> void:
	_base_y = position.y
	_base_y_set = true


# --------------------------------------------------------------- çizim

func _ellipse(c: Vector2, rx: float, ry: float, seg: int = 48) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in seg:
		var a := TAU * i / seg
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _draw() -> void:
	var c := _center()
	var bob := sin(_t * 3.0) * 3.0 if state != State.SLEEPY else 0.0
	c.y += bob
	# gölge
	draw_colored_polygon(_ellipse(Vector2(c.x, _center().y + 132), 150, 20), Color(0, 0, 0, 0.12))
	# ayaklar
	draw_colored_polygon(_ellipse(c + Vector2(-72, 118), 34, 17), RIM)
	draw_colored_polygon(_ellipse(c + Vector2(72, 118), 34, 17), RIM)
	# kulp-kollar
	var wave := sin(_t * 10.0) * 0.4 if state == State.DISCOVER or state == State.HAPPY else 0.0
	draw_arc(c + Vector2(-152, -18), 30, PI * 0.5 - wave, PI * 1.5 - wave, 20, BODY_DARK, 13.0, true)
	draw_arc(c + Vector2(152, -18), 30, -PI * 0.5 + wave, PI * 0.5 + wave, 20, BODY_DARK, 13.0, true)
	# gövde
	draw_colored_polygon(_ellipse(c, 162, 126), BODY_DARK)
	draw_colored_polygon(_ellipse(c + Vector2(0, -6), 158, 118), BODY)
	draw_colored_polygon(_ellipse(c + Vector2(-70, -48), 42, 20), Color(HIGHLIGHT, 0.55))
	draw_colored_polygon(_ellipse(c + Vector2(-112, -16), 10, 8), Color(HIGHLIGHT, 0.5))
	# ağız (kazanın ağzı) + sıvı
	var rim_c := c + Vector2(0, -98)
	draw_colored_polygon(_ellipse(rim_c, 152, 36 + mouth_open * 6), RIM)
	var liquid_ry := 24.0 + mouth_open * 12.0
	draw_colored_polygon(_ellipse(rim_c + Vector2(0, 2), 128, liquid_ry), liquid_color)
	draw_colored_polygon(_ellipse(rim_c + Vector2(-30, -4), 60, liquid_ry * 0.35), Color(liquid_color.lightened(0.3), 0.7))
	for i in 4:
		var bx := sin(_t * 1.7 + i * 1.9) * 90.0
		var by := cos(_t * 2.3 + i) * liquid_ry * 0.4
		draw_circle(rim_c + Vector2(bx, by), 7 + (i % 2) * 4, liquid_color.lightened(0.45))
	# gözler
	var eye_l := c + Vector2(-56, -12)
	var eye_r := c + Vector2(56, -12)
	_draw_eye(eye_l, false)
	_draw_eye(eye_r, _wink)
	# yanaklar
	draw_circle(c + Vector2(-104, 30), 19, CHEEK)
	draw_circle(c + Vector2(104, 30), 19, CHEEK)
	# ağız ifadesi
	var mouth_c := c + Vector2(0, 46)
	match state:
		State.SNEEZE:
			draw_colored_polygon(_ellipse(mouth_c + Vector2(0, 4), 16, 14 * (0.5 + _squint * 0.5)), RIM)
		State.HUNGRY:
			draw_colored_polygon(_ellipse(mouth_c + Vector2(0, 6), 26, 20), RIM)
			draw_colored_polygon(_ellipse(mouth_c + Vector2(0, 14), 14, 8), Color("ff8fa3"))
		State.SLEEPY:
			draw_line(mouth_c + Vector2(-12, 6), mouth_c + Vector2(12, 6), RIM, 5.0, true)
		State.DISCOVER, State.HAPPY:
			var pts := PackedVector2Array()
			for i in 17:
				var a := PI * i / 16.0
				pts.append(mouth_c + Vector2(cos(a) * 30, sin(a) * 24))
			draw_colored_polygon(pts, RIM)
			draw_colored_polygon(_ellipse(mouth_c + Vector2(0, 14), 14, 7), Color("ff8fa3"))
		_:
			if _talk > 0.0:
				var open := absf(sin(_t * 13.0))
				draw_colored_polygon(_ellipse(mouth_c + Vector2(0, 2), 20, 5.0 + 13.0 * open), RIM)
				if open > 0.4:
					draw_colored_polygon(_ellipse(mouth_c + Vector2(0, 7 + 4.0 * open), 10, 4.0 * open), Color("ff8fa3"))
			else:
				draw_arc(mouth_c + Vector2(0, -6), 24, PI * 0.15, PI * 0.85, 16, RIM, 6.0, true)


func _draw_eye(p: Vector2, wink: bool) -> void:
	var closed := state == State.SLEEPY or wink
	if closed:
		draw_arc(p + Vector2(0, -4), 22, PI * 0.15, PI * 0.85, 16, EYE_INK, 6.0, true)
		return
	if _squint > 0.5:
		# >  <
		var s := 1.0 if p.x < _center().x else -1.0
		draw_line(p + Vector2(-16 * s, -14), p + Vector2(14 * s, 0), EYE_INK, 6.0, true)
		draw_line(p + Vector2(14 * s, 0), p + Vector2(-16 * s, 14), EYE_INK, 6.0, true)
		return
	var big := state == State.DISCOVER or state == State.HAPPY
	var r := 34.0 if big else 30.0
	var ry := r * (1.0 - _blink * 0.92)
	draw_colored_polygon(_ellipse(p, r, ry, 32), Color.WHITE)
	draw_polyline(_close(_ellipse(p, r, ry, 32)), EYE_INK.lightened(0.2), 3.0, true)
	if _blink > 0.6:
		return
	var pupil := p + look * 10.0 + Vector2(2, 3)
	draw_circle(pupil, 16.0 if big else 14.0, EYE_INK)
	draw_circle(pupil + Vector2(-5, -6), 5.5, Color.WHITE)
	if big:
		draw_circle(pupil + Vector2(6, 5), 3.0, Color.WHITE)


func _close(pts: PackedVector2Array) -> PackedVector2Array:
	var out := pts.duplicate()
	out.append(pts[0])
	return out

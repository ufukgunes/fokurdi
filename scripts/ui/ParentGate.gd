class_name ParentGate
extends Overlay
## Ebeveyn kilidi: (1) 2 sn basılı tut, (2) yazıyla sorulan toplama sorusu ("yedi artı beş kaç eder?").
## Satın alma, ayarlar ve dış bağlantılar bu kilidin arkasındadır.

signal done(ok: bool)

const HOLD_SEC := 2.0

var _hold_btn: Button
var _hold_t := 0.0
var _holding := false
var _ring: Control
var _question: Label
var _answer: Label
var _pad: GridContainer
var _a := 0
var _b := 0
var _input := ""
var _rng := RandomNumberGenerator.new()


func build() -> void:
	_rng.randomize()
	add_close_button()
	var title := UI.label(Loc.t("ui.parent_hold"), 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(title)
	_question = title
	var holder := CenterContainer.new()
	body.add_child(holder)
	_ring = Control.new()
	_ring.custom_minimum_size = Vector2(170, 170)
	_ring.draw.connect(_draw_ring)
	holder.add_child(_ring)
	_hold_btn = UI.icon_button("👨‍👩‍👧", 130, 64)
	_hold_btn.position = Vector2(20, 20)
	_hold_btn.button_down.connect(func(): _holding = true)
	_hold_btn.button_up.connect(func(): _holding = false)
	_ring.add_child(_hold_btn)
	_answer = UI.label("", 48)
	_answer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_answer.visible = false
	body.add_child(_answer)
	_pad = GridContainer.new()
	_pad.columns = 6
	_pad.add_theme_constant_override("h_separation", 10)
	_pad.add_theme_constant_override("v_separation", 10)
	_pad.visible = false
	body.add_child(_pad)
	for n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]:
		var b := UI.text_button(str(n), 36)
		b.custom_minimum_size = Vector2(84, 76)
		b.pressed.connect(_on_digit.bind(n))
		_pad.add_child(b)
	var del := UI.text_button(Loc.t("ui.backspace"), 26)
	del.custom_minimum_size = Vector2(84, 76)
	del.pressed.connect(_backspace)
	_pad.add_child(del)
	var ok := UI.text_button("✔", 36)
	ok.custom_minimum_size = Vector2(84, 76)
	ok.pressed.connect(_check)
	_pad.add_child(ok)


func _process(delta: float) -> void:
	if _pad.visible:
		return
	if _holding:
		_hold_t += delta
		if _hold_t >= HOLD_SEC:
			_show_question()
	else:
		_hold_t = maxf(0.0, _hold_t - delta * 2.0)
	_ring.queue_redraw()


func _draw_ring() -> void:
	var c := _ring.custom_minimum_size / 2.0
	_ring.draw_arc(c, 80, 0, TAU, 64, Color(0, 0, 0, 0.1), 10.0, true)
	var p := clampf(_hold_t / HOLD_SEC, 0.0, 1.0)
	if p > 0.0:
		_ring.draw_arc(c, 80, -PI / 2.0, -PI / 2.0 + TAU * p, 64, UI.ACCENT, 10.0, true)


func _show_question() -> void:
	_holding = false
	_ring.get_parent().visible = false
	_a = _rng.randi_range(3, 9)
	_b = _rng.randi_range(3, 9)
	_question.text = Loc.f("ui.parent_question", {
		"a": Loc.number_words(_a, Loc.lang),
		"op": Loc.t("ui.op_plus"),
		"b": Loc.number_words(_b, Loc.lang),
	})
	_question.add_theme_font_size_override("font_size", 36)
	_input = ""
	_update_answer()
	_answer.visible = true
	_pad.visible = true


func _on_digit(n: int) -> void:
	if _input.length() < 2:
		_input += str(n)
	_update_answer()


func _backspace() -> void:
	_input = _input.substr(0, maxi(0, _input.length() - 1))
	_update_answer()


func _update_answer() -> void:
	_answer.text = _input if _input != "" else "_"


func _check() -> void:
	if _input != "" and int(_input) == _a + _b:
		_finish(true)
	else:
		Audio.play("wrong")
		UI.wobble(panel, 0.04)
		_show_question()


func _finish(ok: bool) -> void:
	done.emit(ok)
	_closing_ok = true
	close()


var _closing_ok := false


func close() -> void:
	if not _closing_ok:
		done.emit(false)
		_closing_ok = true
	super.close()

class_name WeekChart
extends Control
## Ebeveyn raporu için 7 günlük küçük çubuk grafik (tek seri, tek eksen).
## İnce çubuklar, 4px yuvarlak üst uç, çubuklar arası boşluk; değer etiketi çubuğun üstünde,
## gün adı altında. Renk metin için kullanılmaz (metin daima mürekkep renginde).

const BAR := Color("257de0")        # doğrulandı: açık zeminde kontrast >= 3:1
const BAR_TODAY := Color("1a5fb0")
const AXIS := Color(0, 0, 0, 0.18)
const INK := Color("3b2416")
const MUTED := Color("7a6a5e")

var title := ""
var values: Array = []      # 7 sayı, eskiden yeniye
var labels: Array = []      # 7 gün kısaltması
var unit := ""


func _init() -> void:
	custom_minimum_size = Vector2(440, 210)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_data(t: String, vals: Array, labs: Array, u: String = "") -> void:
	title = t
	values = vals
	labels = labs
	unit = u
	queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	var fs := 18
	draw_string(font, Vector2(0, 20), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, INK)
	if values.is_empty():
		return
	var top := 44.0
	var bottom := size.y - 28.0
	var h := bottom - top
	var n := values.size()
	var slot := size.x / n
	var bar_w := minf(36.0, slot * 0.55)
	var vmax := 0.0
	for v in values:
		vmax = maxf(vmax, float(v))
	draw_line(Vector2(0, bottom), Vector2(size.x, bottom), AXIS, 1.0)
	for i in n:
		var v := float(values[i])
		var cx := slot * (i + 0.5)
		var bh := 0.0 if vmax <= 0.0 else (v / vmax) * (h - 22.0)
		if v > 0.0:
			bh = maxf(bh, 4.0)
			var r := Rect2(cx - bar_w / 2.0, bottom - bh, bar_w, bh)
			var sb := StyleBoxFlat.new()
			sb.bg_color = BAR_TODAY if i == n - 1 else BAR
			sb.corner_radius_top_left = 4
			sb.corner_radius_top_right = 4
			sb.anti_aliasing = true
			draw_style_box(sb, r)
		var vt := str(int(v)) if v > 0.0 else "·"
		draw_string(font, Vector2(cx - 30, bottom - bh - 6), vt, HORIZONTAL_ALIGNMENT_CENTER, 60, fs, INK if v > 0.0 else MUTED)
		draw_string(font, Vector2(cx - 30, size.y - 6), String(labels[i]), HORIZONTAL_ALIGNMENT_CENTER, 60, fs, INK if i == n - 1 else MUTED)


## Son 7 günün verisi: {days: [gün etiketi], discoveries: [], minutes: []}
static func week_series(discovery_log: Dictionary, playtime: Dictionary, lang: String, now_unix: int = -1) -> Dictionary:
	if now_unix < 0:
		now_unix = int(Time.get_unix_time_from_system())
	var tz_bias := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var days: Array = []
	var disc: Array = []
	var mins: Array = []
	var keys: Array = []
	for back in range(6, -1, -1):
		var t := now_unix - back * 86400
		var d := Time.get_datetime_dict_from_unix_time(t + tz_bias)
		keys.append("%04d-%02d-%02d" % [d.year, d.month, d.day])
		days.append(Loc.t("day.%d" % int(d.weekday), lang))
		disc.append(0)
		mins.append(int(float(playtime.get(keys[-1], 0.0)) / 60.0))
	for id in discovery_log:
		var dd := Time.get_datetime_dict_from_unix_time(int(discovery_log[id]) + tz_bias)
		var k := "%04d-%02d-%02d" % [dd.year, dd.month, dd.day]
		var idx := keys.find(k)
		if idx >= 0:
			disc[idx] += 1
	return {"days": days, "discoveries": disc, "minutes": mins, "keys": keys}

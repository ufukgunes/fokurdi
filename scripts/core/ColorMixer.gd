class_name ColorMixer
extends RefCounted
## Boya karışımı: RYB küpünde ara değerleme (Gossett & Chen) + beyaz/siyah ile açma/koyultma.
## Böylece Kırmızı+Sarı=Turuncu, Sarı+Mavi=Yeşil gibi okul öncesi renk kuralları doğru çıkar.

const DROPS := ["R", "Y", "B", "W", "K"]
const DROP_COLORS := {
	"R": Color(0.92, 0.16, 0.16),
	"Y": Color(1.0, 0.86, 0.1),
	"B": Color(0.16, 0.38, 0.85),
	"W": Color(1, 1, 1),
	"K": Color(0.1, 0.1, 0.12),
}
## Şişelerin üstündeki nesne: renk körü çocuk şişeleri biçimden ayırsın, okuma bilmeyen adlandırabilsin
## ("çilekli şişe"). Rengi zaten o olan, çocuğun tanıdığı şeyler.
const DROP_ICONS := {"R": "🍓", "Y": "🍋", "B": "🫐", "W": "🥛", "K": "🐈‍⬛"}
const MAX_DROPS := 9

# RYB küpünün köşeleri -> RGB
const C000 := Color(1.0, 1.0, 1.0)
const C100 := Color(0.92, 0.16, 0.16)
const C010 := Color(1.0, 0.9, 0.1)
const C001 := Color(0.16, 0.38, 0.85)
const C110 := Color(1.0, 0.5, 0.0)
const C101 := Color(0.5, 0.1, 0.6)
const C011 := Color(0.0, 0.62, 0.25)
const C111 := Color(0.32, 0.18, 0.08)


## "R2Y1" -> {"R":2, "Y":1, "B":0, "W":0, "K":0}
static func parse_recipe(s: String) -> Dictionary:
	var out := {"R": 0, "Y": 0, "B": 0, "W": 0, "K": 0}
	var i := 0
	while i < s.length():
		var c := s[i].to_upper()
		i += 1
		var num := ""
		while i < s.length() and s[i].is_valid_int():
			num += s[i]
			i += 1
		if out.has(c):
			out[c] = int(out[c]) + (int(num) if num != "" else 1)
	return out


static func total(drops: Dictionary) -> int:
	var n := 0
	for k in DROPS:
		n += int(drops.get(k, 0))
	return n


static func mix(drops: Dictionary) -> Color:
	var r := float(drops.get("R", 0))
	var y := float(drops.get("Y", 0))
	var b := float(drops.get("B", 0))
	var w := float(drops.get("W", 0))
	var k := float(drops.get("K", 0))
	var chroma := r + y + b
	var all := chroma + w + k
	if all <= 0.0:
		return Color(0.85, 0.93, 0.95)  # boş kazan: açık su rengi
	var base := Color(1, 1, 1)
	if chroma > 0.0:
		var m := maxf(r, maxf(y, b))
		base = ryb_to_rgb(r / m, y / m, b / m)
	var out := base * (chroma / all)
	out += Color(1, 1, 1) * (w / all)
	out += Color(0.08, 0.08, 0.1) * (k / all)
	# Sadece beyaz/siyah olduğunda chroma=0: base katkısı zaten 0.
	out.a = 1.0
	return out


static func ryb_to_rgb(r: float, y: float, b: float) -> Color:
	var c00 := C000.lerp(C100, r)
	var c01 := C001.lerp(C101, r)
	var c10 := C010.lerp(C110, r)
	var c11 := C011.lerp(C111, r)
	var c0 := c00.lerp(c10, y)
	var c1 := c01.lerp(c11, y)
	var c := c0.lerp(c1, b)
	c.a = 1.0
	return c


static func distance(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()

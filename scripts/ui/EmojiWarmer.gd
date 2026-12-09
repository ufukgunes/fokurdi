class_name EmojiWarmer
extends Control
## Emoji gliflerini açılışta, görünmez biçimde, kare başına birkaç tane çizerek yazı tipi önbelleğine alır.
## İlk kitap/raf açılışındaki takılmayı önler (tools/Perf.tscn: soğuk kitap ~3 kat yavaş).
## Kendi işi bitince silinir.

const PER_FRAME := 12

var _jobs: Array = []   # [metin, punto]


## Raf ve kitapta kullanılan boyutlar (ItemIcon.EMOJI_SCALE ile aynı hesap).
static func sizes() -> Array[int]:
	return [int(Shelf.SLOT * ItemIcon.EMOJI_SCALE), int(104 * ItemIcon.EMOJI_SCALE)]


static func build_jobs(ids: Array) -> Array:
	var out: Array = []
	var seen := {}
	for fs in sizes():
		for id in ids:
			var icon := GameData.icon(String(id))
			var key := "%s@%d" % [icon, fs]
			if seen.has(key):
				continue
			seen[key] = true
			out.append([icon, fs])
	return out


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	size = Vector2(200, 200)


func start(ids: Array) -> void:
	_jobs = build_jobs(ids)


func remaining() -> int:
	return _jobs.size()


func _process(_delta: float) -> void:
	if _jobs.is_empty():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var f := get_theme_default_font()
	for i in mini(PER_FRAME, _jobs.size()):
		var job: Array = _jobs.pop_front()
		draw_string(f, Vector2(0, 100), job[0], HORIZONTAL_ALIGNMENT_LEFT, -1, job[1])

class_name EmojiWarmer
extends Control
## Emoji gliflerini açılışta, görünmez biçimde, kare başına birkaç tane çizerek yazı tipi önbelleğine alır.
## İlk raf/kitap açılışındaki takılmayı önler (tools/Perf.tscn, bütün öğeler açıkken: ilk laboratuvar 573 ms yerine
## 251 ms, en uzun kare 177 ms yerine 18 ms). Emoji yazı tipi sabit boylu olduğu için (UI.emoji_font, karar #77) bütün puntolar tek
## önbelleği paylaşır: her emoji bir kez çizilir. Kendi işi bitince silinir.

const PER_FRAME := 12

var _jobs: Array = []   # [metin, punto]


## Çizim boyu: önbellek boydan bağımsız, rafın boyu kullanılır.
const SIZE := 58


## Isıtılacak öğeler: ücretsiz ve sahip olunan laboratuvarlarınki. Açılmamış laboratuvarın emojileri (her biri
## ~70 KB bellek) ancak o laboratuvar görülünce çizilir.
static func owned_item_ids() -> Array:
	return GameData.item_ids.filter(func(id): return Store.is_pack_owned(GameData.items[id].pack))


static func build_jobs(ids: Array) -> Array:
	var out: Array = []
	var seen := {}
	for id in ids:
		var icon := GameData.icon(String(id))
		if seen.has(icon):
			continue
		seen[icon] = true
		out.append([icon, SIZE])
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

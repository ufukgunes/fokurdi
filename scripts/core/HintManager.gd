class_name HintManager
extends RefCounted
## 3 kademeli ipucu: (1) kategori, (2) bir malzeme, (3) ikinci malzemenin silueti.

const MAX_LEVEL := 3


## İpucu için kullanılacak tarifi seçer: en çok malzemesi bilinen tarif tercih edilir.
static func choose_recipe(item_id: String, recipes_by_result: Dictionary, known: Array) -> Dictionary:
	var options: Array = recipes_by_result.get(item_id, [])
	var best: Dictionary = {}
	var best_score := -1
	for r in options:
		var score := int(known.has(r.a)) + int(known.has(r.b))
		if score > best_score:
			best_score = score
			best = r
	return best


## İpucu içeriği: {level, category, first, second, second_known}
static func hint_for(item_id: String, level: int, items: Dictionary, recipes_by_result: Dictionary, known: Array) -> Dictionary:
	var r := choose_recipe(item_id, recipes_by_result, known)
	var out := {"level": level, "category": items.get(item_id, {}).get("category", ""), "first": "", "second": "", "second_known": false}
	if r.is_empty():
		return out
	# Bilinen malzemeyi önce söyle.
	var first: String = r.a
	var second: String = r.b
	if not known.has(first) and known.has(second):
		first = r.b
		second = r.a
	if level >= 2:
		out.first = first
	if level >= 3:
		out.second = second
		out.second_known = known.has(second)
	return out

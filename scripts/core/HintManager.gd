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


## Takılan çocuk için: şu an yapılabilecek, henüz keşfedilmemiş bir tarif önerir.
## Öncelik: (1) aktif siparişin istediği öğe, (2) ona giden yoldaki bir ara adım, (3) en "kolay" yeni keşif.
## Sonuç: {a, b, result} ya da {}.
## lab_pack: çocuğun bulunduğu laboratuvar; o paketin tarifleri önce önerilir (Uzay'da takılana Ev tarifi değil).
static func suggest_pair(known: Array, recipes: Dictionary, items: Dictionary, owned_packs: Array, prefer: String = "", lab_pack: String = "home") -> Dictionary:
	var have := {}
	for id in known:
		have[id] = true
	var candidates: Array = []
	for r in recipes.values():
		if have.has(r.a) and have.has(r.b) and not have.has(r.result):
			if RecipeResolver.is_available(items.get(r.result, {}), owned_packs):
				candidates.append(r)
	if candidates.is_empty():
		return {}
	if prefer != "" and not have.has(prefer):
		for r in candidates:
			if r.result == prefer:
				return r
		# Siparişe giden yoldaki ara adım: istenen öğenin bir malzemesini üreten tarif
		var rbr := {}
		for r in recipes.values():
			if not rbr.has(r.result):
				rbr[r.result] = []
			rbr[r.result].append(r)
		for pr in rbr.get(prefer, []):
			for c in candidates:
				if c.result == pr.a or c.result == pr.b:
					return c
	# Önce bulunulan laboratuvarın paketi, sonra Ev, sonra diğerleri; aynı sıradakilerde CSV'de önce
	# gelen (daha temel) tarif. candidates CSV sırasında toplandı.
	var best: Dictionary = candidates[0]
	var best_rank := _rank(best, items, lab_pack)
	for c in candidates:
		var rk := _rank(c, items, lab_pack)
		if rk < best_rank:
			best = c
			best_rank = rk
	return best


static func _rank(r: Dictionary, items: Dictionary, lab_pack: String) -> int:
	var pack: String = items.get(r.result, {}).get("pack", "")
	if pack == lab_pack:
		return 0
	return 1 if pack == "home" else 2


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

class_name OrderManager
extends RefCounted
## Müşteri siparişlerini seçer. Kural: sipariş her zaman o an yapılabilir olmalı
## (istenen öğe ya biliniyor ya da bilinenlerden en fazla MAX_STEPS adımda yapılabiliyor).

const MAX_STEPS := 2
const FIRST_ORDER := "o_rabbit_rain"


static func known_list(discovered: Array, base: Array) -> Array:
	var out: Array = base.duplicate()
	out.append_array(discovered)
	return out


static func is_doable(order: Dictionary, known: Array, recipes: Dictionary, items: Dictionary, owned_packs: Array) -> bool:
	var wants: String = order.wants
	if not RecipeResolver.is_available(items.get(wants, {}), owned_packs):
		return false
	var reach := RecipeResolver.reachable(known, recipes, items, owned_packs, MAX_STEPS)
	return reach.has(wants)


## Uygun bir sipariş döndürür; yoksa {}.
## Önce yapılmamış siparişler (en düşük eşikten); hepsi bittiyse tekrar siparişleri (1 yıldız).
static func pick(orders: Array, done: Array, discovered: Array, base: Array, recipes: Dictionary,
		items: Dictionary, owned_packs: Array, rng: RandomNumberGenerator, exclude: String = "",
		prefer_pack: String = "") -> Dictionary:
	var known := known_list(discovered, base)
	var n_disc := discovered.size()
	if not done.has(FIRST_ORDER):
		for o in orders:
			if o.id == FIRST_ORDER and is_doable(o, known, recipes, items, owned_packs):
				return o
	var fresh: Array = []
	for o in orders:
		if done.has(o.id) or o.id == exclude:
			continue
		if int(o.min_discoveries) > n_disc:
			continue
		if is_doable(o, known, recipes, items, owned_packs):
			fresh.append(o)
	fresh = _prefer(fresh, items, prefer_pack)
	if not fresh.is_empty():
		fresh.sort_custom(func(x, y): return int(x.min_discoveries) < int(y.min_discoveries))
		var window := mini(3, fresh.size())
		return fresh[rng.randi_range(0, window - 1)]
	# Tekrar siparişleri: zaten bilinen öğeler, düşük ödül.
	var repeat: Array = []
	for o in orders:
		if done.has(o.id) and o.id != exclude and known.has(o.wants):
			repeat.append(o)
	if repeat.is_empty():
		return {}
	repeat = _prefer(repeat, items, prefer_pack)
	var r: Dictionary = repeat[rng.randi_range(0, repeat.size() - 1)].duplicate()
	r["stars"] = 1
	r["repeat"] = true
	return r


## O anki laboratuvarın öğesini isteyen siparişler varsa yalnız onlar (Dinozor'da Kazıcı Hamster gelsin);
## yoksa liste aynen kalır.
static func _prefer(list: Array, items: Dictionary, pack: String) -> Array:
	if pack == "":
		return list
	var mine: Array = []
	for o in list:
		if String(items.get(o.wants, {}).get("pack", "")) == pack:
			mine.append(o)
	return mine if not mine.is_empty() else list

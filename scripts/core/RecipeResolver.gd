class_name RecipeResolver
extends RefCounted
## İki malzemeyi sırasız eşleştirir. Saf fonksiyonlar: test edilebilir, autoload'a bağımlı değil.

enum Status { NONE, OK, LOCKED }


static func key(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a


## Sonuç: {status, result, pack}
##  NONE   -> tarif yok (hapşırık)
##  LOCKED -> sonuç kilitli bir pakette ("Büyüğünü çağır" akışı)
##  OK     -> result üretilir
static func resolve(a: String, b: String, recipes: Dictionary, items: Dictionary, owned_packs: Array) -> Dictionary:
	var k := key(a, b)
	if not recipes.has(k):
		return {"status": Status.NONE, "result": "", "pack": ""}
	var result: String = recipes[k].result
	var it: Dictionary = items.get(result, {})
	var pack: String = it.get("pack", "home")
	if not is_available(it, owned_packs):
		return {"status": Status.LOCKED, "result": result, "pack": pack}
	return {"status": Status.OK, "result": result, "pack": pack}


## Öğe oyuncuya açık mı? Ücretsiz paket, sahip olunan paket veya deneme tarifi.
static func is_available(it: Dictionary, owned_packs: Array) -> bool:
	if it.is_empty():
		return false
	var pack: String = it.get("pack", "home")
	if pack in ["home", "color"] or owned_packs.has(pack):
		return true
	return it.get("trial", false)


## Bilinen öğelerden (known) `steps` adımda yapılabilecek her şey (bilinenler dahil).
static func reachable(known: Array, recipes: Dictionary, items: Dictionary, owned_packs: Array, steps: int = -1) -> Dictionary:
	var have := {}
	for id in known:
		have[id] = true
	var i := 0
	while steps < 0 or i < steps:
		var added := []
		for r in recipes.values():
			if have.has(r.a) and have.has(r.b) and not have.has(r.result):
				if is_available(items.get(r.result, {}), owned_packs):
					added.append(r.result)
		if added.is_empty():
			break
		for id in added:
			have[id] = true
		i += 1
	return have

class_name ContentValidator
extends RefCounted
## İçerik doğrulayıcı: yayından önce tablo hatalarını yakalar.
## - yetim öğe (tarifi olmayan), bilinmeyen öğeye referans
## - BFS ile ulaşılabilirlik (yalnız ücretsiz içerik + tüm paketler senaryosu)
## - deneme tariflerinin ücretsiz içerikle yapılabilmesi
## - ikon tekrarı, eksik çeviriler, siparişlerin min_discoveries eşiğinde yapılabilirliği
## Kullanım: ContentValidator.validate(GameData) -> {errors: [], warnings: []}


static func validate(gd: Node) -> Dictionary:
	var errors: Array[String] = []
	var warnings: Array[String] = []
	for e in gd.load_errors:
		errors.append(e)

	var items: Dictionary = gd.items
	var recipes: Dictionary = gd.recipes

	# Paketler
	for id in items:
		if not gd.packs.has(items[id].pack):
			errors.append("Öğe '%s' bilinmeyen pakette: %s" % [id, items[id].pack])

	# İkon tekrarları
	var icons := {}
	for id in gd.item_ids:
		var ic: String = items[id].icon
		if icons.has(ic):
			errors.append("İkon tekrarı %s: '%s' ve '%s'" % [ic, icons[ic], id])
		icons[ic] = id

	# Tarif referansları
	for r in recipes.values():
		for field in ["a", "b", "result"]:
			if not items.has(r[field]):
				errors.append("Tarif %s+%s: bilinmeyen öğe '%s'" % [r.a, r.b, r[field]])
		if r.result == r.a or r.result == r.b:
			warnings.append("Tarif %s+%s kendi malzemesini üretiyor" % [r.a, r.b])

	# Yetim öğeler
	for id in gd.item_ids:
		if not items[id].is_base and not gd.recipes_by_result.has(id):
			errors.append("Öğe '%s' hiçbir tarifle yapılamıyor" % id)

	# Ulaşılabilirlik: (1) yalnız ücretsiz içerik
	var free_owned: Array = []
	var reach_free := RecipeResolver.reachable(gd.base_items(free_owned), recipes, items, free_owned)
	for id in gd.item_ids:
		var it: Dictionary = items[id]
		if RecipeResolver.is_available(it, free_owned) and not reach_free.has(id):
			errors.append("Ücretsiz içerikte ulaşılamıyor: '%s'" % id)
	# (2) tüm paketler
	var all_owned: Array = gd.pack_ids.duplicate()
	var reach_all := RecipeResolver.reachable(gd.base_items(all_owned), recipes, items, all_owned)
	for id in gd.item_ids:
		if not reach_all.has(id):
			errors.append("Tüm paketlerle bile ulaşılamıyor: '%s'" % id)

	# Çeviriler
	for lang in gd.languages:
		var table: Dictionary = gd.strings[lang]
		for id in gd.item_ids:
			if not table.has("item." + id):
				errors.append("[%s] eksik ad: item.%s" % [lang, id])
			if not table.has("fact." + id):
				warnings.append("[%s] bilgi kartı yok: fact.%s" % [lang, id])
		for cat in GameData.CATEGORY_ORDER:
			if not table.has("cat." + cat):
				errors.append("[%s] eksik kategori adı: cat.%s" % [lang, cat])
		for pack in gd.pack_ids:
			if not table.has("pack." + pack):
				errors.append("[%s] eksik paket adı: pack.%s" % [lang, pack])
		for c in gd.customers:
			if not table.has("customer." + c):
				errors.append("[%s] eksik müşteri adı: customer.%s" % [lang, c])
		for o in gd.orders:
			if not table.has("order." + o.id):
				errors.append("[%s] eksik sipariş repliği: order.%s" % [lang, o.id])
		for o in gd.color_orders:
			if not table.has("color." + o.id):
				errors.append("[%s] eksik renk adı: color.%s" % [lang, o.id])
		for h in gd.wardrobe:
			if not table.has("hat." + h.id):
				errors.append("[%s] eksik şapka adı: hat.%s" % [lang, h.id])

	# Kategoriler
	for id in gd.item_ids:
		if not GameData.CATEGORY_ORDER.has(items[id].category):
			errors.append("Öğe '%s' bilinmeyen kategoride: %s" % [id, items[id].category])

	# Siparişler
	var order_ids := {}
	for o in gd.orders:
		if order_ids.has(o.id):
			errors.append("Sipariş id tekrarı: %s" % o.id)
		order_ids[o.id] = true
		if not gd.customers.has(o.customer):
			errors.append("Sipariş %s: bilinmeyen müşteri '%s'" % [o.id, o.customer])
		if not items.has(o.wants):
			errors.append("Sipariş %s: bilinmeyen öğe '%s'" % [o.id, o.wants])
			continue
		if not reach_all.has(o.wants):
			errors.append("Sipariş %s: '%s' ulaşılamaz" % [o.id, o.wants])
		var cost := min_discoveries_needed(o.wants, gd.base_items(all_owned), gd.recipes_by_result)
		if cost > int(o.min_discoveries) + 12:
			warnings.append("Sipariş %s: '%s' için en az %d keşif gerekiyor ama eşik %d" % [o.id, o.wants, cost, o.min_discoveries])

	# Renk siparişleri
	for o in gd.color_orders:
		if ColorMixer.total(o.drops) > ColorMixer.MAX_DROPS:
			errors.append("Renk siparişi %s: %d damladan fazla" % [o.id, ColorMixer.MAX_DROPS])

	# Gardırop
	for h in gd.wardrobe:
		if h.pack != "" and not gd.packs.has(h.pack):
			errors.append("Şapka %s: bilinmeyen paket %s" % [h.id, h.pack])

	return {"errors": errors, "warnings": warnings}


## Bir öğeyi yapmak için gereken en az keşif sayısı (tarif ağacındaki temel olmayan düğüm sayısı, yaklaşık).
static func min_discoveries_needed(target: String, base: Array, recipes_by_result: Dictionary) -> int:
	var memo := {}
	var visiting := {}
	var s := _needed_set(target, base, recipes_by_result, memo, visiting)
	return s.size()


static func _needed_set(id: String, base: Array, rbr: Dictionary, memo: Dictionary, visiting: Dictionary) -> Dictionary:
	if base.has(id):
		return {}
	if memo.has(id):
		return memo[id]
	if visiting.has(id):
		return {"__cycle__": true}
	visiting[id] = true
	var best: Dictionary = {}
	var found := false
	for r in rbr.get(id, []):
		var sa := _needed_set(r.a, base, rbr, memo, visiting)
		var sb := _needed_set(r.b, base, rbr, memo, visiting)
		if sa.has("__cycle__") or sb.has("__cycle__"):
			continue
		var u := sa.duplicate()
		u.merge(sb)
		u[id] = true
		if not found or u.size() < best.size():
			best = u
			found = true
	visiting.erase(id)
	if not found:
		best = {"__cycle__": true}
	memo[id] = best
	return best

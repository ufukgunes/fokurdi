extends Node
## Tasarım aracı: tempo eğrisi (spec 5.4). Rastgele iki malzeme deneyen bir çocuğu simüle eder ve
## her keşif sayısında "denemelerin yüzde kaçı YENİ bir öğe verir"i ölçer (ipucu/sipariş/yönlendirme yok:
## en kötü durum). Düşük oran = çocuk tıkanır; ipucu ve "şunu denesek mi?" dürtmesi orada devreye girmeli.
##   godot --headless --path . res://tools/Balance.tscn [-- --pack=space [--focus]]
## --focus: çocuk yeni paketin öğeleriyle oynar (çiftin en az biri o paketten).
## --unreleased: "Yakında" paketleri de yükler (ör. --pack=dino --unreleased).
## --shelf=N: çocuk yalnız rafın ilk N öğesiyle oynar (laboratuvardaki raf sırası: paket öğeleri,
## sonra paket tariflerinin malzemeleri, sonra diğerleri). Ekranda ~10 öğe görünür.

const RUNS := 30


func _ready() -> void:
	var pack := "home"
	var focus := false
	var shelf_n := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pack="):
			pack = a.substr(7)
		if a == "--focus":
			focus = true
		if a.begins_with("--shelf="):
			shelf_n = int(a.substr(8))
		if a == "--unreleased":
			GameData.include_unreleased = true
			GameData.load_all(GameData.DATA_DIR)
	var owned: Array = ["home", "color"] if pack == "home" else ["home", "color", pack]
	var base := GameData.base_items(owned)
	var start: Array = base.duplicate()
	if pack != "home":
		# Başka paket: Ev Laboratuvarı'nın tamamı biliniyor varsay
		for id in GameData.discoverable_in_pack("home"):
			start.append(id)
		# Deneme (trial) öğeleri Ev'de zaten bulunmuş olur (Yıldız = Güneş + Güneş ...)
		for id in GameData.discoverable_in_pack(pack):
			if GameData.items[id].get("trial", false):
				start.append(id)
	var target := GameData.discoverable_in_pack(pack)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var sum_rate := {}     # keşif sayısı -> oran toplamı
	var cnt := {}
	for run in RUNS:
		var known: Array = start.duplicate()
		var found := 0
		for id in known:
			if GameData.pack_of(id) == pack and not GameData.items[id].get("is_base", false):
				found += 1
		while found < target.size():
			var pool: Array = shelf_order(known, pack).slice(0, shelf_n) if shelf_n > 0 else known
			var good := good_pairs(pool, owned, pack if focus else "", known)
			var rate: float = good.rate
			sum_rate[found] = sum_rate.get(found, 0.0) + rate
			cnt[found] = cnt.get(found, 0) + 1
			if good.results.is_empty() and shelf_n > 0:
				# Görünen rafta yeni bir şey kalmadı: çocuk rafı kaydırır (oran 0 olarak kaydedildi)
				good = good_pairs(known, owned, pack if focus else "")
			if good.results.is_empty():
				break
			# Yeni öğe veren çiftlerden biri (ağırlıklı) bulunur
			var pick := rng.randi_range(0, good.weight - 1)
			var res := ""
			for e in good.results:
				pick -= int(e[1])
				if pick < 0:
					res = e[0]
					break
			known.append(res)
			if GameData.pack_of(res) == pack:
				found += 1
	print("Paket: %s  (%d keşif, %d simülasyon, ipucusuz rastgele deneme%s%s)" % [pack, target.size(), RUNS, ", odaklı: en az bir öğe bu paketten" if focus else "", (", rafın ilk %d öğesi" % shelf_n) if shelf_n > 0 else ""])
	print("keşif  yeni-veren deneme oranı  ~deneme/keşif")
	var buckets := [[0, 10], [10, 20], [20, 35], [35, 50], [50, target.size()]]
	for bk in buckets:
		var s := 0.0
		var n := 0
		for k in range(bk[0], mini(bk[1], target.size())):
			s += sum_rate.get(k, 0.0)
			n += cnt.get(k, 0)
		if n == 0:
			continue
		var avg := s / n
		print("%2d-%-3d %8.1f%%  %18.1f" % [bk[0], bk[1], avg * 100.0, (1.0 / avg) if avg > 0 else INF])
	var worst := 1.0
	var worst_at := -1
	for k in cnt:
		var avg: float = sum_rate[k] / cnt[k]
		if avg < worst:
			worst = avg
			worst_at = k
	print("En zor an: %d. keşiften sonra, oran %.1f%% (~%d deneme)" % [worst_at, worst * 100.0, int(1.0 / maxf(worst, 0.0001))])
	get_tree().quit()


## Bilinenlerden rastgele seçilen bir çiftin (sıra önemsiz, aynı öğe iki kez dahil) yeni öğe verme olasılığı
## ve yeni öğe veren çiftler: {rate, weight, results: [[sonuç, ağırlık]]}.
## Laboratuvar rafının sırası (LabScreen.available_items ile aynı kural).
static func shelf_order(known: Array, pack: String) -> Array:
	if pack == "home":
		return known
	var useful := LabScreen.pack_ingredients(pack)
	var first: Array = []
	var helpers: Array = []
	var rest: Array = []
	for id in known:
		if GameData.pack_of(id) == pack:
			first.append(id)
		elif useful.has(id):
			helpers.append(id)
		else:
			rest.append(id)
	return first + helpers + rest


## all_known: sonucun zaten bilinip bilinmediği buna göre (varsayılan: known).
static func good_pairs(known: Array, owned: Array, focus_pack: String = "", all_known: Array = []) -> Dictionary:
	var weight := 0
	var total := 0
	var results: Array = []
	var known_set := {}
	for k in (all_known if not all_known.is_empty() else known):
		known_set[k] = true
	for i in known.size():
		for j in range(i, known.size()):
			if focus_pack != "" and GameData.pack_of(known[i]) != focus_pack and GameData.pack_of(known[j]) != focus_pack:
				continue
			var w := 1 if i == j else 2
			total += w
			var r: Dictionary = GameData.recipes.get(RecipeResolver.key(known[i], known[j]), {})
			if r.is_empty() or known_set.has(r.result):
				continue
			if not RecipeResolver.is_available(GameData.items.get(r.result, {}), owned):
				continue
			weight += w
			results.append([r.result, w])
	return {"rate": float(weight) / float(total) if total > 0 else 0.0, "weight": weight, "results": results}

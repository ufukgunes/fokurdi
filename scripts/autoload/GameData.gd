extends Node
## Tüm içerik tablolarını res://data/*.csv dosyalarından yükler.
## Yeni paket = yeni satırlar + görseller; kod değişmez.

const DATA_DIR := "res://data/"
const FREE_PACKS := ["home", "color"]
const CATEGORY_ORDER := ["element", "nature", "weather", "plants", "animals", "things", "food", "space"]

var items: Dictionary = {}            # id -> {id, pack, category, icon, is_big, is_base, trial, concept}
var item_ids: Array[String] = []      # CSV sırası
var recipes: Dictionary = {}          # "a|b" -> {a, b, result}
var recipes_by_result: Dictionary = {}  # result -> Array[Dictionary]
var packs: Dictionary = {}            # id -> {id, icon, status, product_id, sort, learn_icons}
var pack_ids: Array[String] = []
var customers: Dictionary = {}        # id -> {id, icon, color}
var orders: Array[Dictionary] = []
var color_orders: Array[Dictionary] = []
var wardrobe: Array[Dictionary] = []
var experiments: Array[Dictionary] = []  # {id, icon, unlock}: Ebeveyn Alanı "Evde Deneyin" kartları
var strings: Dictionary = {}          # lang -> {key: text}
var languages: Array[String] = []
var load_errors: PackedStringArray = PackedStringArray()
## false: "soon" (henüz satışta olmayan) paketlerin öğe/tarif/siparişleri oyuna yüklenmez.
## İçerik doğrulayıcı taslakları denetlemek için true ile ayrı bir örnek kullanır.
var include_unreleased := false


func _init() -> void:
	load_all(DATA_DIR)


func load_all(dir: String) -> void:
	items.clear(); item_ids.clear(); recipes.clear(); recipes_by_result.clear()
	packs.clear(); pack_ids.clear(); customers.clear(); orders.clear()
	color_orders.clear(); wardrobe.clear(); experiments.clear(); strings.clear(); languages.clear()
	load_errors = PackedStringArray()

	for row in read_csv(dir + "packs.csv"):
		row["sort"] = int(row.get("sort", "0"))
		packs[row.id] = row
	pack_ids.assign(packs.keys())
	pack_ids.sort_custom(func(a, b): return packs[a].sort < packs[b].sort)

	for row in read_csv(dir + "items.csv"):
		var id: String = row.id
		var row_pack: String = row.get("pack", "home")
		if not include_unreleased and packs.get(row_pack, {}).get("status", "") == "soon":
			continue
		if items.has(id):
			load_errors.append("items.csv: tekrar eden id '%s'" % id)
			continue
		items[id] = {
			"id": id,
			"pack": row.get("pack", "home"),
			"category": row.get("category", "nature"),
			"icon": row.get("icon", "?"),
			"is_big": row.get("is_big", "0") == "1",
			"is_base": row.get("is_base", "0") == "1",
			"trial": row.get("trial", "0") == "1",
			"concept": row.get("concept", ""),
		}
		item_ids.append(id)

	for row in read_csv(dir + "recipes.csv"):
		if not include_unreleased and not (items.has(row.a) and items.has(row.b) and items.has(row.result)):
			continue
		var k := RecipeResolver.key(row.a, row.b)
		if recipes.has(k):
			load_errors.append("recipes.csv: '%s + %s' iki kez tanımlı" % [row.a, row.b])
			continue
		var r := {"a": row.a, "b": row.b, "result": row.result}
		recipes[k] = r
		if not recipes_by_result.has(row.result):
			recipes_by_result[row.result] = []
		recipes_by_result[row.result].append(r)

	for row in read_csv(dir + "customers.csv"):
		customers[row.id] = row

	for row in read_csv(dir + "orders.csv"):
		if not include_unreleased and not items.has(row.get("wants", "")):
			continue
		row["min_discoveries"] = int(row.get("min_discoveries", "0"))
		row["stars"] = int(row.get("stars", "1"))
		orders.append(row)

	for row in read_csv(dir + "color_orders.csv"):
		row["difficulty"] = int(row.get("difficulty", "1"))
		row["tolerance"] = float(row.get("tolerance", "0.08"))
		row["stars"] = int(row.get("stars", "1"))
		row["drops"] = ColorMixer.parse_recipe(row.recipe)
		orders_sanity_color(row)
		color_orders.append(row)

	for row in read_csv(dir + "wardrobe.csv"):
		row["cost"] = int(row.get("cost", "0"))
		wardrobe.append(row)

	for row in read_csv(dir + "experiments.csv"):
		# Kilidi yayında olmayan bir öğeye bağlı deney gösterilmez
		if not include_unreleased and row.get("unlock", "") != "" and not items.has(row.unlock):
			continue
		experiments.append(row)

	_load_strings(dir + "translations.csv")


func orders_sanity_color(row: Dictionary) -> void:
	var total := 0
	for v in row.drops.values():
		total += int(v)
	if total == 0:
		load_errors.append("color_orders.csv: '%s' tarifi boş" % row.id)


func _load_strings(path: String) -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		load_errors.append("translations.csv açılamadı")
		return
	var header := PackedStringArray()
	while not f.eof_reached():
		var line := f.get_csv_line()
		if _is_blank(line):
			continue
		if header.is_empty():
			header = line
			header[0] = header[0].trim_prefix("﻿")
			for i in range(1, header.size()):
				var lang := header[i].strip_edges()
				languages.append(lang)
				strings[lang] = {}
			continue
		var key := line[0].strip_edges()
		for i in range(1, mini(header.size(), line.size())):
			var text := line[i].replace("\r", "")  # Windows satır sonu artığı
			if text != "":
				strings[languages[i - 1]][key] = text


static func _is_blank(line: PackedStringArray) -> bool:
	if line.size() == 0:
		return true
	if line.size() == 1 and line[0].strip_edges() == "":
		return true
	return line[0].begins_with("#")


## Başlık satırlı CSV -> Array[Dictionary]. '#' ile başlayan satırlar yorumdur.
static func read_csv(path: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("CSV açılamadı: " + path)
		return rows
	var header := PackedStringArray()
	while not f.eof_reached():
		var line := f.get_csv_line()
		if _is_blank(line):
			continue
		if header.is_empty():
			header = line
			header[0] = header[0].trim_prefix("﻿")
			continue
		var row := {}
		for i in header.size():
			row[header[i].strip_edges()] = line[i].strip_edges() if i < line.size() else ""
		rows.append(row)
	return rows


# ---------------------------------------------------------------- yardımcılar

func has_item(id: String) -> bool:
	return items.has(id)


func item(id: String) -> Dictionary:
	return items.get(id, {})


func icon(id: String) -> String:
	return items.get(id, {}).get("icon", "❔")


func is_base(id: String) -> bool:
	return items.get(id, {}).get("is_base", false)


func is_big(id: String) -> bool:
	return items.get(id, {}).get("is_big", false)


func pack_of(id: String) -> String:
	return items.get(id, {}).get("pack", "home")


func items_in_pack(pack: String) -> Array[String]:
	var out: Array[String] = []
	for id in item_ids:
		if items[id].pack == pack:
			out.append(id)
	return out


## Keşfedilebilir (temel olmayan) öğeler.
func discoverable_in_pack(pack: String) -> Array[String]:
	var out: Array[String] = []
	for id in item_ids:
		if items[id].pack == pack and not items[id].is_base:
			out.append(id)
	return out


func base_items(owned_packs: Array) -> Array[String]:
	var out: Array[String] = []
	for id in item_ids:
		var it: Dictionary = items[id]
		if it.is_base and (it.pack in FREE_PACKS or owned_packs.has(it.pack)):
			out.append(id)
	return out


func is_free_pack(pack: String) -> bool:
	return pack in FREE_PACKS


func color_order(id: String) -> Dictionary:
	for o in color_orders:
		if o.id == id:
			return o
	return {}


func hat(id: String) -> Dictionary:
	for h in wardrobe:
		if h.id == id:
			return h
	return {}


## İçeriği yüklü laboratuvar paketleri (Renk Kazanı hariç), harita sırasıyla.
func lab_packs() -> Array[String]:
	var out: Array[String] = []
	for p in pack_ids:
		if p != "color" and not discoverable_in_pack(p).is_empty():
			out.append(p)
	return out
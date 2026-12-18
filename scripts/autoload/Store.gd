extends Node
## Uygulama içi satın alma soyutlaması. Arka uçlar: scripts/store/*Backend.gd
##   Google Play (BillingClient eklentisi) · App Store (IOSInAppPurchase eklentisi, StoreKit 2) · Mock (yalnız debug)
## Ürünler yalnızca tek seferlik (non-consumable). Coin, enerji, şans kutusu yok.
##
## Arayüz: query_products(), purchase(id), restore(), is_pack_owned(pack), price(id)
## Sinyaller: purchase_completed(id), purchase_failed(id, reason), purchase_pending(id),
##            restore_finished, products_updated

signal purchase_completed(product_id: String)
signal purchase_failed(product_id: String, reason: String)
signal purchase_pending(product_id: String)
signal restore_finished
signal products_updated

const PACK_ALL := "pack_all"

enum Backend { MOCK, GOOGLE_PLAY, APP_STORE, NONE }

var backend: Backend = Backend.NONE
var impl: StoreBackend
## Ürün id -> yerel fiyat metni (mağazadan gelir).
var prices: Dictionary = {}
var store_ready := false
## Web deneme sürümü (dışa aktarma ön ayarı "Web (deneme)", özellik etiketi "playtest"):
## mağaza yok, satışta olan paketler herkese açık. Mobil ön ayarlarda bu etiket yok (testle korunur).
var playtest := OS.has_feature("playtest")
## Sadece mock: testlerin hızlandırması için.
var mock_delay := 0.6:
	set(v):
		mock_delay = v
		if impl is MockBackend:
			(impl as MockBackend).delay = v


func _ready() -> void:
	_select_backend()
	query_products()


func _select_backend() -> void:
	if impl:
		impl.queue_free()
	if OS.get_name() == "Android" and PlayBillingBackend.is_available():
		impl = PlayBillingBackend.new()
		backend = Backend.GOOGLE_PLAY
	elif OS.get_name() == "iOS" and AppStoreBackend.is_available():
		impl = AppStoreBackend.new()
		backend = Backend.APP_STORE
	elif OS.is_debug_build():
		impl = MockBackend.new()
		(impl as MockBackend).delay = mock_delay
		backend = Backend.MOCK
	else:
		# Yayın derlemesinde sahte mağaza ASLA etkin olmamalı.
		impl = StoreBackend.new()
		backend = Backend.NONE
	add_child(impl)
	impl.ready_changed.connect(func(r): store_ready = r)
	impl.prices_updated.connect(_on_prices)
	impl.purchased.connect(_grant)
	impl.purchase_pending.connect(func(pid): purchase_pending.emit(pid))
	impl.purchase_failed.connect(func(pid, reason): purchase_failed.emit(pid, reason))
	impl.owned_list.connect(_on_owned_list)
	impl.restore_done.connect(func(): restore_finished.emit())


func is_mock() -> bool:
	return backend == Backend.MOCK


func is_available() -> bool:
	return backend != Backend.NONE


func all_product_ids() -> PackedStringArray:
	var ids := PackedStringArray([PACK_ALL])
	for pack in GameData.pack_ids:
		var pid: String = GameData.packs[pack].get("product_id", "")
		if pid != "" and GameData.packs[pack].get("status", "") == "paid":
			ids.append(pid)
	return ids


func owned_products() -> Array:
	return SaveManager.owned_packs()


## Sahip olunan paket id'leri ("space" ...). pack_all hepsini (gelecekteki paketler dahil) açar.
func owned_pack_ids() -> Array:
	var out: Array = []
	for pack in GameData.pack_ids:
		if is_pack_owned(pack):
			out.append(pack)
	return out


func is_pack_owned(pack: String) -> bool:
	if GameData.is_free_pack(pack):
		return true
	if playtest and GameData.packs.get(pack, {}).get("status", "") == "paid":
		return true
	var owned := owned_products()
	if owned.has(PACK_ALL):
		return true
	var pid: String = GameData.packs.get(pack, {}).get("product_id", "")
	return pid != "" and owned.has(pid)


func product_for_pack(pack: String) -> String:
	return GameData.packs.get(pack, {}).get("product_id", "")


func query_products() -> void:
	impl.start(all_product_ids())


func _on_prices(p: Dictionary) -> void:
	prices.merge(p, true)
	products_updated.emit()


func price(product_id: String) -> String:
	return prices.get(product_id, "")


func purchase(product_id: String) -> void:
	if backend == Backend.NONE:
		purchase_failed.emit(product_id, "unavailable")
		return
	impl.purchase(product_id)


func restore() -> void:
	impl.restore()


## Mağazanın bildirdiği sahip olunanlar. authoritative=true ise (Play'in tam listesi)
## önbellek bununla değiştirilir (iade edilenler kapanır); değilse yalnızca eklenir.
## purchase_completed yalnız yeni açılan ürünler için yayılır: liste her açılışta ve uygulamaya her dönüşte
## gelir, zaten sahip olunanlar için ekranlar (raf, harita) boşuna yeniden kurulmasın.
func _on_owned_list(ids: Array, authoritative: bool) -> void:
	var cache: Array = SaveManager.device.owned_packs_cache
	var before := cache.duplicate()
	var valid := all_product_ids()
	if authoritative:
		var fresh: Array = []
		for id in ids:
			if valid.has(id) and not fresh.has(id):
				fresh.append(id)
		SaveManager.device.owned_packs_cache = fresh
	else:
		for id in ids:
			if valid.has(id) and not cache.has(id):
				cache.append(id)
	SaveManager.save_device()
	var emitted: Array = []
	for id in ids:
		if valid.has(id) and not before.has(id) and not emitted.has(id):
			emitted.append(id)
			purchase_completed.emit(id)


func _grant(product_id: String) -> void:
	if not all_product_ids().has(product_id):
		return
	var owned: Array = SaveManager.device.owned_packs_cache
	if not owned.has(product_id):
		owned.append(product_id)
	SaveManager.save_device()
	purchase_completed.emit(product_id)


## Sadece debug: test için satın alımları geri al.
func debug_clear_purchases() -> void:
	if OS.is_debug_build():
		SaveManager.device.owned_packs_cache = []
		SaveManager.save_device()

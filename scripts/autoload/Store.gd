extends Node
## Uygulama içi satın alma soyutlaması (Android / iOS / Editör-mock).
## Ürünler yalnızca tek seferlik (non-consumable). Coin, enerji, şans kutusu yok.
##
## Arayüz: query_products(), purchase(id), restore(), is_pack_owned(pack)
## Sinyaller: purchase_completed(id), purchase_failed(id, reason), restore_finished, products_updated

signal purchase_completed(product_id: String)
signal purchase_failed(product_id: String, reason: String)
signal restore_finished
signal products_updated

const PACK_ALL := "pack_all"
const PRODUCT_PACKS := {
	"pack_space": "space",
	"pack_ocean": "ocean",
	"pack_dino": "dino",
	"pack_bakery": "bakery",
	"pack_winter": "winter",
	"pack_forest": "forest",
}

enum Backend { MOCK, GOOGLE_PLAY, APP_STORE, NONE }

var backend: Backend = Backend.MOCK
## Ürün id -> yerel fiyat metni (mağazadan gelir; mock'ta örnek).
var prices: Dictionary = {}
var mock_delay := 0.6


func _ready() -> void:
	backend = _detect_backend()
	query_products()


func _detect_backend() -> Backend:
	# TODO(hafta 5-6): Google Play Billing ("GodotGooglePlayBilling") ve iOS StoreKit
	# ("InAppStore") eklentileri bağlanınca Backend.GOOGLE_PLAY / APP_STORE burada seçilecek.
	return _fallback_backend()


func _fallback_backend() -> Backend:
	# Yayın derlemesinde sahte mağaza ASLA etkin olmamalı.
	return Backend.MOCK if OS.is_debug_build() else Backend.NONE


func is_mock() -> bool:
	return backend == Backend.MOCK


func owned_products() -> Array:
	return SaveManager.data.owned_packs_cache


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
	var owned := owned_products()
	if owned.has(PACK_ALL):
		return true
	var pid: String = GameData.packs.get(pack, {}).get("product_id", "")
	return pid != "" and owned.has(pid)


func product_for_pack(pack: String) -> String:
	return GameData.packs.get(pack, {}).get("product_id", "")


func query_products() -> void:
	match backend:
		Backend.MOCK:
			prices = {"pack_space": "₺49,99", "pack_ocean": "₺49,99", "pack_dino": "₺49,99",
				"pack_bakery": "₺49,99", "pack_winter": "₺49,99", "pack_forest": "₺49,99",
				PACK_ALL: "₺149,99"}
			products_updated.emit()
		_:
			pass


func price(product_id: String) -> String:
	return prices.get(product_id, "")


func purchase(product_id: String) -> void:
	match backend:
		Backend.MOCK:
			await get_tree().create_timer(mock_delay).timeout
			_grant(product_id)
		_:
			purchase_failed.emit(product_id, "unavailable")


func restore() -> void:
	match backend:
		Backend.MOCK:
			await get_tree().create_timer(mock_delay).timeout
			restore_finished.emit()
		_:
			restore_finished.emit()


func _grant(product_id: String) -> void:
	var owned: Array = SaveManager.data.owned_packs_cache
	if not owned.has(product_id):
		owned.append(product_id)
	SaveManager.mark_dirty()
	SaveManager.save_now()
	purchase_completed.emit(product_id)


## Sadece debug: test için satın alımları geri al.
func debug_clear_purchases() -> void:
	if OS.is_debug_build():
		SaveManager.data.owned_packs_cache = []
		SaveManager.mark_dirty()

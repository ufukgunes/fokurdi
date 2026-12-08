class_name StoreBackend
extends Node
## Mağaza arka ucu arayüzü. Store.gd yalnızca bu sinyalleri ve metotları kullanır.
## Ürünlerin tümü tek seferlik (non-consumable).

signal ready_changed(ready: bool)
signal prices_updated(prices: Dictionary)       # ürün id -> yerel fiyat metni
signal purchased(product_id: String)            # ödeme onaylandı -> içeriği aç
signal purchase_pending(product_id: String)     # ödeme bekliyor (ör. nakit/aile onayı) -> henüz açma
signal purchase_failed(product_id: String, reason: String)
signal owned_list(product_ids: Array, authoritative: bool)  # mağazanın bildirdiği sahip olunanlar
signal restore_done

var product_ids: PackedStringArray = PackedStringArray()


func backend_name() -> String:
	return "base"


func start(ids: PackedStringArray) -> void:
	product_ids = ids


func purchase(_product_id: String) -> void:
	pass


func restore() -> void:
	restore_done.emit()
